###### The main MCMC function  #####
#
# Model Y  = int + act(X%*%W)%*%A + error
#
# Y     := nx1 vector of responses
# X     := nxp matrix of covariates
# Xp    := npxp matrix of covariates for prediction
# M     := number of neurons
# act   := activation function
# act_p := derivitive of act
# a,b   := variance priors are InvGamma(a,b)
# L     := number of HMC leapfrog steps
# eps   := initial HMC stepsize
#
####################################


FFNN <- function(X,Y,Xp=NULL,
                 M=10,act=function(x){pmax(x,0)},act_p=function(x){x>0},
                 L=10,eps=0.001,keep_draws=FALSE,
                 iters=5000,burn=2000,thin=5,update=Inf){

  X     <- cbind(1,X)
  n     <- length(Y)
  p     <- ncol(X)
  np    <- 0
  if(!is.null(Xp)){
    Xp <- cbind(1,Xp)
    np <- nrow(Xp)
  }

 # Initial values

  W     <- 0.5*scale(matrix(rnorm(p*M),p,M))
  initW <- W
  actXW <- act(X%*%W)
  XX    <- cbind(1,actXW)
  init  <- solve(t(XX)%*%XX+0.01*diag(M+1),t(XX)%*%Y)
  A     <- init[-1]
  int   <- init[1]
  sig2e <- var(Y)/2
  taue  <- 1/sig2e
  sig2w <- rep(0.1,M)
  tauw  <- 1/sig2w
  taug  <- 1/var(A)
  sig2a <- 1/(taue*taug)

  dat   <- list(Y=Y-int,X=X,A=A,sig2e=sig2e,sig2w=sig2w,act=act,act_p=act_p)

 # Keep track for MCMC samples
  M1      <- 0
  M2      <- 0
  P1      <- 0
  P2      <- 0 
  W1      <- matrix(0,iters,p)
  sigw    <- matrix(0,iters,p)
  A_samps <- NULL
  W_samps <- NULL
  if(keep_draws){
    A_samps <- matrix(0,iters,M)
    W_samps <- array(0,c(iters,p,M))
  }
  att     <- acc <- 0
  MH      <- eps

 tik <- proc.time()[3]
 for(iter in 1:iters){

  for(tn in 1:thin){

    # Gibbs for the intercept
      R    <- Y-actXW%*%A
      VVV  <- n/sig2e + 0.0001
      MMM  <- sum(R)/sig2e
      int  <- rnorm(1,MMM/VVV,1/sqrt(VVV))
      R    <- R-int
 
   # Gibbs for A (one at a time)
      for(m in 1:M){
       R    <- R + actXW[,m]*A[m]
       VVV  <- sum(actXW[,m]^2)/sig2e + 1/sig2a
       MMM  <- sum(actXW[,m]*R)/sig2e
       A[m] <- rnorm(1,MMM/VVV,1/sqrt(VVV))
       R    <- R-actXW[,m]*A[m]
      }

   # Gibbs for precisions/variances

     be      <- rgamma(1,1,taue+1)
     taue    <- rgamma(1,n/2+M/2+1/2,sum((Y-int-actXW%*%A)^2)/2+
                                     sum(A*A*taug)/2+be)

     bw      <- rgamma(p,1,tauw+p^2)
     tauw    <- rgamma(p,M/2+1/2,rowSums(W^2)/2+bw)
   
     bg      <- rgamma(1,1,taug+M^2)
     taug    <- rgamma(1,M/2+1/2,sum(A*A*taue)/2+bg)

     sig2e   <- 1/taue
     sig2w   <- 1/tauw
     sig2a   <- 1/(taue*taug)

   # HMC for W

    dat$A     <- A
    dat$sig2e <- sig2e
    dat$sig2w <- sig2w
    dat$Y     <- Y-int
    att       <- att + 1
    hmc       <- HMC(U=neg_log_post, grad_U=grad_neg_log_post, 
                     current_q=W, epsilon=MH, L=L, others=dat)
    W         <- hmc$q
    actXW     <- act(X%*%W)
    acc       <- acc + hmc$accept

    # Tune the HMC sampler
    if(iter<burn){if(att>50){
      if(acc/att < 0.7){MH <- MH*0.8}
      if(acc/att > 0.9){MH <- MH*1.2}
      acc <- att <- 0
    }}


   } # end thin

    # Plot current iteration
    if(iter%%update==0){
      par(mfrow=c(2,2))
      MMM    <- int + actXW%*%A
      plot(MMM,Y,main=iter,col=gray(0.5),cex=.2,
           xlab="Fitted mean",ylab="Observed")
      abline(0,1)
      plot(sig2a,abs(A))
      image(W,main=acc[1]/att[1])
      image(initW,main="Inits")
    }

   if(iter>burn){
     MMM    <- int + actXW%*%A
     M1     <- M1  + MMM/(iters-burn)
     M2     <- M2  + (MMM^2)/(iters-burn)
     if(np>0){
       MMM    <- int + act(Xp%*%W)%*%A
       P1     <- P1  + MMM/(iters-burn)
       P2     <- P2  + (MMM^2)/(iters-burn)
     }
    }
    if(keep_draws){
      A_samps[iter,]  <- A
      W_samps[iter,,] <- W
    }
    sigw[iter,] <- sqrt(sig2w)
    W1[iter,]   <- W[,1]
 }
 tok <- proc.time()[3]

 out <- list(post_mn   = M1,
             post_sd   = sqrt(M2-M1^2),
             pred_mn   = P1,
             pred_sd   = sqrt(P2-P1^2),
             sigw      = sigw,
             W1        = W1,
             A         = A_samps,
             W         = W_samps,
             acc_rate  = acc/att,
             final_eps = eps,
             time      = tok-tik)
return(out)}


####### negative log posterior and gradient for W   ########

neg_log_post <- function(W,dat){
    MN  <- dat$act(dat$X%*%W)%*%dat$A
    NLP <- sum((dat$Y-MN)^2)/dat$sig2e + 
           sum(rowSums(W^2)/dat$sig2w)
return(0.5*NLP)}

grad_neg_log_post <- function(W,dat){
    XW  <- dat$X%*%W
    RX  <- sweep(dat$X,1,dat$Y-dat$act(XW)%*%dat$A,"*")
    SA  <- sweep(dat$act_p(XW),2,dat$A,"*")
    GR  <- -t(RX)%*%SA/dat$sig2e + 
           sweep(W,1,dat$sig2w,"/")
return(GR)}


#####   Generic HMC function   ######
HMC = function (U, grad_U, current_q, epsilon=0.01, L=10, others)
{

  q = current_q
  p = rnorm(length(q),0,1)  # independent standard normal variates
  current_p = p

  # Make a half step for momentum at the beginning

  p = p - epsilon * grad_U(q,others) / 2

  # Alternate full steps for position and momentum
  for (i in 1:L)
  {
    # Make a full step for the position
    q = q + epsilon * p

    # Make a full step for the momentum, except at end of trajectory

    if (i!=L) p = p - epsilon * grad_U(q,others)
  }

  # Make a half step for momentum at the end.

  p = p - epsilon * grad_U(q,others) / 2

  # Negate momentum at end of trajectory to make the proposal symmetric

  p = -p

  # Evaluate potential & kinetic energies at start & end of trajectory

  current_U = U(current_q,others)
  current_K = sum(current_p^2) / 2
  proposed_U = U(q,others)
  proposed_K = sum(p^2) / 2

  # Accept or reject the state at end of trajectory, returning either
  # the position at the end of the trajectory or the initial position

  R <- current_U-proposed_U+current_K-proposed_K
  R <- ifelse(is.na(R),-Inf,R)

  if (log(runif(1)) < R)
  {
     list(q=q, accept=TRUE)
  }
  else
  {
    list(q=current_q, accept=FALSE)
  }

}

