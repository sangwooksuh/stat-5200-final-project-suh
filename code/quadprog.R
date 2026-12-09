# Earlier estimator for the optional comparison. Centering allows an intercept.
simplex <- function(X,y,penalty) {
  X <- scale(X,scale=FALSE)
  y <- y-mean(y)
  n <- ncol(X)
  H <- crossprod(X)/nrow(X)+diag(penalty,n)
  b <- drop(crossprod(X,y))/nrow(X)
  # Solve on a candidate subset for speed. Verify optimality against all
  # omitted coordinates, falling back to the full problem if needed.
  solve_on <- function(j) {
    k <- length(j)
    w <- numeric(n)
    w[j] <- quadprog::solve.QP(H[j,j,drop=FALSE],b[j],
      cbind(1,diag(k)),c(1,rep(0,k)),meq=1)$solution
    pmax(w,0)/sum(pmax(w,0))
  }
  j <- seq_len(n)
  if(n>40) {
    repeat {
      A <- H[j,j,drop=FALSE]
      u <- solve(A,cbind(b[j],1))
      candidate <- u[,1]+u[,2]*(1-sum(u[,1]))/sum(u[,2])
      if(all(candidate>=0)) break
      j <- j[candidate>0]
    }
  }
  w <- solve_on(j)
  grad <- drop(H%*%w)-b
  if(min(grad)<sum(w*grad)-1e-9*max(abs(H))) w <- solve_on(seq_len(n))
  stopifnot(abs(sum(w)-1)<1e-8,all(w>=0))
  w
}
fit_quadprog <- function(C,Treat,pre,post) {
  A <- C[,pre,drop=FALSE]
  sigma <- sd(as.vector(A[,-1]-A[,-ncol(A)]))
  w <- simplex(t(A),colMeans(Treat[,pre,drop=FALSE]),
               sqrt(nrow(Treat)*sum(post))*sigma^2)
  l <- simplex(A,rowMeans(C[,post,drop=FALSE]),1e-8*sigma^2)
  g <- colMeans(Treat)-drop(crossprod(w,C))
  simple <- colMeans(Treat)-colMeans(C)
  list(w=w,l=l,sdid=mean(g[post])-sum(l*g[pre]),
       did=mean(simple[post])-mean(simple[pre]),
       ordinary= simple-mean(simple[pre]), synthetic=g-sum(l*g[pre]),
       unit_only=g-mean(g[pre]))
}
