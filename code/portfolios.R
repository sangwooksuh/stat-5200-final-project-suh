# Each row of X represents a publisher, each column an identified provider.
# Resampling weights are constant across months for a given publisher.
portfolio_month <- function(d, sites, baseline, W) {
  ids <- union(baseline, as.character(d$company))
  X <- matrix(0, length(sites), length(ids))
  ix <- cbind(match(d$site,sites),match(d$company,ids))
  stopifnot(!anyNA(ix),!anyDuplicated(as.data.frame(ix)))
  X[ix] <- d$products
  n <- colSums(W)
  avg <- function(x) drop(crossprod(x,W))/n
  within <- rowSums(X^2)/rowSums(X)^2
  active <- is.finite(within)
  within[!active] <- 0
  X <- 1*(X>0)
  size <- rowSums(X)
  reach <- crossprod(X,W)
  ties <- colSums(reach)
  top <- seq_len(10)
  other <- 11:length(baseline)
  # Multiplicities weight pairs of distinct original publishers. A sampled
  # publisher never contributes an artificial perfect match with itself.
  shared <- tcrossprod(X)
  union_size <- outer(size,size,"+")-shared
  valid <- union_size>0
  diag(valid) <- FALSE
  pair_sum <- function(A) colSums(W*(A %*% W))
  similarity <- shared/pmax(union_size,1)
  similarity[!valid] <- 0
  j <- pair_sum(similarity)/pair_sum(1*valid)
  # Draw one provider uniformly from each of two nonempty portfolios.
  # This separates overlap in provider identity from the Jaccard denominator.
  norm <- shared/outer(pmax(size,1),pmax(size,1))
  nonempty <- outer(active,active,"*")
  diag(norm) <- diag(nonempty) <- 0
  equal_match <- pair_sum(norm)/pair_sum(nonempty)
  # Probability of a provider match for two links from distinct publishers.
  diag(shared) <- 0
  possible <- outer(size,size)
  diag(possible) <- 0
  cross <- pair_sum(shared)/pair_sum(possible)
  stopifnot(all(j>=0 & j<=1),all(ties>0))
  data.table(draw=seq_along(n)-1L,
    large=100*avg(rowSums(X[,top]))/length(top),
    other=100*avg(rowSums(X[,other]))/length(other),
    add_large=100*avg(tabulate(ix[d$add & ix[,2] %in% top,1],length(sites)))/length(top),
    add_other=100*avg(tabulate(ix[d$add & ix[,2] %in% other,1],length(sites)))/length(other),
    link_hhi=colSums(reach^2)/ties^2,
    top_link_share=100*colSums(reach[top,])/ties,
    jaccard=j, equal_match=equal_match, cross_match=cross, within_hhi=avg(within)/avg(active),
    mean_size=avg(size))
}

portfolio_panel <- function(panel,links,baseline,B=999L) {
  set.seed(5201)
  rbindlist(lapply(0:1,function(g) {
    sites <- sort(unique(panel[treated==g,site]))
    n <- length(sites)
    W <- cbind(rep(1,n),rmultinom(B,n,rep(1,n)))
    x <- links[site %in% sites & m>=-8]
    x[,portfolio_month(.SD,sites,baseline,W),by=m][,treated:=g]
  }))
}

portfolio_contrasts <- function(x,window) {
  if(window=="April") x <- x[m>=-1]
  if(window=="Early") x <- x[m < -4 | m>=0]
  if(window=="Placebo") x <- x[m<0]
  cut <- if(window=="Placebo") -4 else 0
  z <- melt(x,id.vars=c("draw","treated","m"),variable.name="measure")
  z <- z[,.(value=mean(value)),by=.(draw,measure,cell=paste0(
    ifelse(treated==1,"T","C"),ifelse(m<cut,"0","1")))]
  a <- dcast(z,draw+measure~cell,value.var="value")
  a[,measure:=as.character(measure)]
  a[,effect:=(T1-T0)-(C1-C0)]
  a[,scale:="level"]
  # Proportional effects compare growth factors, then compare size groups.
  extra <- lapply(c("","add_"),function(prefix) {
    big <- a[measure==paste0(prefix,"large")][order(draw)]
    small <- a[measure==paste0(prefix,"other")][order(draw)]
    stopifnot(identical(big$draw,small$draw))
    gap <- copy(big)
    ratio <- copy(big)
    for (v in c("T0","T1","C0","C1")) {
      gap[[v]] <- big[[v]]-small[[v]]
      ratio[[v]] <- big[[v]]/small[[v]]
    }
    gap[,measure:=paste0(prefix,"gap")]
    gap[,effect:=(T1-T0)-(C1-C0)]
    ratio[,measure:=paste0(prefix,"large_over_other")]
    rel <- rbind(big,small,ratio)
    rel[,effect:=100*((T1/T0)/(C1/C0)-1)]
    rel[,scale:="relative_pct"]
    rbind(gap,rel)
  })
  a <- rbindlist(c(list(a),extra))
  stopifnot(all(is.finite(a$effect)))
  ci <- a[draw>0,.(lower=quantile(effect,.025),upper=quantile(effect,.975)),
          by=.(measure,scale)]
  ans <- merge(a[draw==0],ci,by=c("measure","scale"))
  ans[,draw:=NULL]
  ans[,baseline:=window]
  ans[]
}
