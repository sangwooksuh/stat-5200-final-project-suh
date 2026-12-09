# Controls precede treated publishers. Only selected months enter the fit.
fit <- function(C,Treat,pre,post) {
  Y <- rbind(C,Treat)[,c(which(pre),which(post)),drop=FALSE]
  model <- synthdid::synthdid_estimate(Y, N0=nrow(C), T0=sum(pre))
  weights <- attr(model,"weights")
  w <- as.numeric(weights$omega)
  l <- as.numeric(weights$lambda)
  tau <- as.numeric(model)
  g <- colMeans(Treat)-drop(crossprod(w,C))
  simple <- colMeans(Treat)-colMeans(C)
  stopifnot(abs(tau-(mean(g[post])-sum(l*g[pre])))<1e-7,
            abs(sum(w)-1)<1e-7,abs(sum(l)-1)<1e-7)
  list(w=w,l=l,sdid=tau,
       did=mean(simple[post])-mean(simple[pre]),
       ordinary= simple-mean(simple[pre]), synthetic=g-sum(l*g[pre]),
       unit_only=g-mean(g[pre]))
}

as_panel_matrix <- function(z,v) {
  d <- z[is.finite(get(v)),.(site,treated,m,y=get(v))]
  stopifnot(!anyDuplicated(d,by=c("site","m")))
  wide <- dcast(d,site+treated~m,value.var="y")
  months <- as.integer(names(wide)[-(1:2)])
  Y <- as.matrix(wide[, -(1:2)])
  stopifnot(all(is.finite(Y)),all(diff(months)==1))
  list(months=months, sites=wide$site[wide$treated==0],
       controls=Y[wide$treated==0,,drop=FALSE],
       treated=Y[wide$treated==1,,drop=FALSE])
}

run_one <- function(z,v,label,short,fit,B) {
  panel_matrix <- as_panel_matrix(z,v)
  m <- panel_matrix$months
  C <- panel_matrix$controls
  T1 <- panel_matrix$treated
  pre <- m < if(short) -4 else 0
  post <- m>=0
  f <- fit(C,T1,pre,post)
  baseline <- did(z[!short | m< -4 | m>=0],v)$estimate
  stopifnot(abs(f$did-baseline)<1e-7, sum(post)==20)
  window <- if(short) "Through Dec" else "Full"
  draws <- replicate(B,{
    a <- fit(C[sample.int(nrow(C),replace=TRUE),,drop=FALSE],
             T1[sample.int(nrow(T1),replace=TRUE),,drop=FALSE],pre,post)
    c(a$did,a$sdid)
  })
  ci <- t(apply(draws,1,quantile,c(.025,.975)))
  tag <- function(x) cbind(data.table(outcome=label,baseline_window=window),x)
  list(est=tag(data.table(method=c("DiD","SDID"),estimate=c(f$did,f$sdid),
          lower=ci[,1],upper=ci[,2],pre_months=sum(pre),controls=nrow(C),
          treated=nrow(T1))),
       units=tag(data.table(site=panel_matrix$sites,weight=f$w)),
       times=tag(data.table(month=month_label(m[pre]),weight=f$l)),
       diag=tag(data.table(effective_controls=1/sum(f$w^2),
                   largest_weight=max(f$w),effective_months=1/sum(f$l^2))),
       path=tag(data.table(m,month=month_label(m),treated_mean=colMeans(T1),
                 control_mean=colMeans(C),weighted_control=drop(crossprod(f$w,C)),
                 DiD=f$ordinary,SDID=f$synthetic,unit_only=f$unit_only)))
}

run_models <- function(spec,fit,B) {
  set.seed(5200)
  runs <- list()
  for (label in names(spec)) {
    for (short in c(FALSE,TRUE)) {
      runs[[length(runs)+1L]] <- run_one(spec[[label]][[1]],spec[[label]][[2]],
                                        label,short,fit,B)
    }
  }
  runs
}
