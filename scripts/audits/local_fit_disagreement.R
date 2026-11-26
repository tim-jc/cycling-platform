# Research-only analysis of immutable G3B.3C.1 and focused provenance tables.
divide <- function(a, b) if (b > 0) a/b else NA_real_
lag_cor <- function(x, k) {
  if (length(x) <= k+1L) return(NA_real_)
  a <- head(x, -k); b <- tail(x, -k)
  ok <- is.finite(a) & is.finite(b)
  if (sum(ok) < 2L || length(unique(a[ok])) < 2L || length(unique(b[ok])) < 2L) return(NA_real_)
  cor(a[ok], b[ok])
}

structure_metrics <- function(d) {
  stopifnot(length(d) > 0, all(is.finite(d)))
  n <- length(d); s <- sign(d); nz <- s[s != 0]
  p <- sum(s > 0); m <- sum(s < 0)
  a <- head(s, -1L); b <- tail(s, -1L)
  adj <- sum(a != 0 & b != 0)
  switches <- sum(a*b < 0)
  runs <- rle(s)
  longest <- function(k) max(c(0, runs$lengths[runs$values == k]))
  csum <- c(0, cumsum(d))
  c(n = n, positive = p, negative = m, zero = n-p-m, dominance = divide(max(p,m),p+m),
    adjacent_nonzero = adj, switches = switches, frequency = divide(switches,adj),
    expected_fixed_zero_positions = if (p+m > 1) adj * 2*p*m/((p+m)*(p+m-1)) else NA_real_,
    expected_all_positions = if (n > 1) 2*p*m/n else NA_real_,
    state_changes = sum(a != b),
    expected_state_changes = if (n > 1) n-(p^2+m^2+(n-p-m)^2)/n else NA_real_,
    compressed_switches = sum(head(nz,-1L)*tail(nz,-1L) < 0),
    compressed_frequency = divide(sum(head(nz,-1L)*tail(nz,-1L) < 0),length(nz)-1),
    expected_compressed = if (p+m > 1) 2*p*m/(p+m) else NA_real_,
    expected_compressed_frequency = if (p+m > 1) 2*p*m/((p+m)*(p+m-1)) else NA_real_,
    expected_iid_frequency = if (p+m > 0) 2*p*m/(p+m)^2 else NA_real_,
    longest_pos = longest(1), longest_neg = longest(-1),
    signed = sum(d), absolute = sum(abs(d)), positive_m = sum(pmax(d,0)), negative_m = sum(pmax(-d,0)),
    cancellation = 1-divide(abs(sum(d)),sum(abs(d))), largest = max(abs(d)),
    largest_share = divide(max(abs(d)),sum(abs(d))),
    top5_share = divide(sum(head(sort(abs(d),decreasing=TRUE),ceiling(.05*n))),sum(abs(d))),
    max_positive = max(csum), max_negative_magnitude = -min(csum), max_absolute = max(abs(csum)),
    range = diff(range(csum)), rise = max(csum-cummin(csum)), drawdown = max(cummax(csum)-csum),
    detrended_max = max(abs(csum-seq(0,tail(csum,1),length.out=n+1))))
}

permute_values <- function(d, groups = rep(1,length(d))) {
  for (i in split(seq_along(d),groups)) d[i] <- d[i[sample.int(length(i))]]
  d
}

eligible_blocks <- function(x) {
  i <- which(!is.na(x$sequence) & is.finite(x$signed))
  split(i,cumsum(c(TRUE,diff(i)!=1 | diff(x$sequence[i])!=0))[seq_along(i)])
}

window_blocks <- function(seconds, scale, clock=FALSE) {
  n <- length(seconds)
  if (!clock) return(lapply(seq_len(n %/% scale),function(j) seq.int((j-1)*scale+1,j*scale)))
  # Exact fixed elapsed bins from sequence start; only wholly supported bins
  # with both edges on observed pair boundaries are retained.
  t <- c(0,cumsum(seconds))
  left <- match(seq(0,tail(t,1),by=scale),t)
  if (length(left)<2) return(list())
  lapply(which(!is.na(head(left,-1)) & !is.na(tail(left,-1))), function(j)
    seq.int(left[j],left[j+1]-1))
}

reference <- function(d, groups, seed, paths=TRUE) {
  reps <- 999L
  set.seed(seed,kind="Mersenne-Twister",sample.kind="Rejection")
  metrics <- function(v) {
    s <- sign(v); s[s==0] <- NA
    c(structure_metrics(v)[c("switches","state_changes","longest_pos","longest_neg","max_positive",
      "max_negative_magnitude","max_absolute","range","rise","drawdown","detrended_max")],
      lag1_signed=lag_cor(v,1),lag1_absolute=lag_cor(abs(v),1),lag1_sign=lag_cor(s,1))
  }
  observed <- metrics(d)
  keys <- names(observed)
  sims <- replicate(reps,{
    v <- permute_values(d,groups)
    stopifnot(identical(sort(v),sort(d)))
    c(metrics(v), if (paths) cumsum(v))
  })
  stat <- sims[seq_along(keys),,drop=FALSE]
  q <- t(apply(stat,1,quantile,c(.05,.5,.95),na.rm=TRUE))
  rank <- function(x,y) {
    x <- x[is.finite(x)]
    if (!length(x) || !is.finite(y)) return(NA_real_)
    mean(x<y)+.5*mean(x==y)
  }
  mid <- vapply(seq_along(keys),function(i) rank(stat[i,],observed[keys[i]]),0)
  half <- vapply(seq_along(keys),function(i)
    abs(rank(stat[i,1:499],observed[keys[i]])-rank(stat[i,500:999],observed[keys[i]])),0)
  path <- if(paths) rbind(0,sims[-seq_along(keys),,drop=FALSE]) else NULL
  list(stats=data.frame(metric=keys,observed=unname(observed[keys]),q05=q[,1],median=q[,2],
       q95=q[,3],midrank=mid,split_rank_delta=half,seed=seed,reps=reps,
       defined_references=rowSums(is.finite(stat))),
       envelope=if(paths) t(apply(path,1,quantile,c(.05,.5,.95))),
       draws=if(paths) path[,1:12,drop=FALSE])
}

run_local <- function(audits,out) {
  c1 <- file.path(audits,"gps-cumulative-disagreement-g3b3c1-v1-2026-11-26")
  prior <- file.path(audits,"garmin-fit-strava-provenance-v1-15562928333-2026-11-23")
  cases <- c("kingston","cannon_street","underground_car_park","ordinary_control")
  dat <- setNames(lapply(cases,function(k) read.csv(file.path(c1,paste0(k,"_intervals.csv")))),cases)
  totals <- read.csv(file.path(c1,"comparison.csv"))
  for (k in cases) {
    v <- dat[[k]]
    x <- v[!is.na(v$sequence),]
    t <- subset(totals,case==k & population=="primary")
    stopifnot(nrow(x)==t$pairs, abs(sum(x$signed)-t$signed_m)<1e-7,
              abs(sum(abs(x$signed))-t$absolute_m)<1e-7,
              max(abs(v$signed-(v$geographic-v$reported)),na.rm=TRUE)<1e-8)
  }
  st <- subset(read.csv(file.path(prior,"kingston_segment_comparison.csv")),
               representation=="STRAVA_RAW_AND_SILVER")
  dat$strava_kingston <- data.frame(from=st$from_sample_index,to=st$to_sample_index,
    seconds=st$elapsed_time_difference_seconds,geographic=st$geographic_displacement_metres,
    reported=st$device_distance_difference_metres,signed=st$gps_device_distance_signed_difference_metres,
    sequence=1L)
  stopifnot(all(dat$strava_kingston$seconds>0),all(is.finite(dat$strava_kingston$signed)),
            all(head(st$to_sample_index,-1)==tail(st$from_sample_index,-1)))
  cp <- subset(dat$underground_car_park,endpoint_eligible & is.na(sequence))
  stopifnot(nrow(cp)==70,all(cp$timer_pause),all(cp$signed>0))
  write.csv(cp,file.path(out,"car_park_endpoint_only.csv"),row.names=FALSE)
  rows <- list(); lag <- list(); sims <- list(); fs <- list(); runs <- list()
  emit <- function(v,k,kind,scale) {
    m <- structure_metrics(v$signed)
    cbind(data.frame(case=k,kind=kind,scale=scale,sequence=v$sequence[1],
      from=v$from[1],to=tail(v$to,1),seconds=sum(v$seconds),geographic=sum(v$geographic),
      reported=sum(v$reported),max_pair_seconds=max(v$seconds),
      longest_pair_abs=abs(v$signed[which.max(v$seconds)]),zero_displacement=sum(v$geographic==0),
      reading_pair=any(k=="kingston" & v$from==10420)),as.data.frame(as.list(m)))
  }
  serial <- function(v,k,kind) {
    signs <- sign(v$signed); signs[signs==0] <- NA
    do.call(rbind,lapply(c(1L,2L,5L),function(j)
      data.frame(case=k,kind=kind,sequence=v$sequence[1],from=v$from[1],to=tail(v$to,1),
                 lag_pairs=j,signed=lag_cor(v$signed,j),absolute=lag_cor(abs(v$signed),j),
                 nonzero_sign=lag_cor(signs,j))))
  }
  for (k in names(dat)) for (i in eligible_blocks(dat[[k]])) {
    v <- dat[[k]][i,]
    rows[[length(rows)+1]] <- emit(v,k,"sequence",NA)
    lag[[length(lag)+1]] <- serial(v,k,"sequence")
    for (clock in c(FALSE,TRUE)) for (scale in if(clock) c(30L,120L,300L) else c(12L,36L,120L)) {
      windows <- window_blocks(v$seconds,scale,clock)
      if(length(windows)) rows[[length(rows)+1]] <- do.call(rbind,lapply(windows,function(j)
        emit(v[j,],k,if(clock) "seconds" else "pairs",scale)))
    }
  }
  # Focus windows specified by previously reviewed references, not a data scan.
  focuses <- list(kingston_fit=c("kingston",1448,1477),kingston_strava=c("strava_kingston",1459,1472),
    reading=c("kingston",10415,10426),cannon=c("cannon_street",87,110),
    car_park=c("underground_car_park",350,375),control=c("ordinary_control",775,795))
  j <- 0L
  pdf(file.path(out,"focus_trajectories.pdf"),width=11,height=15)
  par(mfrow=c(6,2),mar=c(3,4,2,1))
  for (name in names(focuses)) {
    f <- focuses[[name]]; k <- f[1]; orig <- dat[[k]]
    w <- orig[orig$from>=as.integer(f[2]) & orig$to<=as.integer(f[3]),]
    blocks <- eligible_blocks(w)
    fs[[name]] <- cbind(focus=name,case=k,w[c("from","to","seconds","geographic","reported","signed","sequence")])
    plot(w$to,w$signed,type="n",xlab="Ending observation",ylab="Signed m",main=name)
    abline(h=0,col="grey"); points(w$to,w$signed,pch=16,col=ifelse(is.na(w$sequence),"red","black"))
    rug(w$to[is.na(w$sequence)],col="red")
    # Shared axes within each focused case, no lines across sequence boundaries.
    ymax <- max(.01, sum(abs(w$signed[!is.na(w$sequence)]),na.rm=TRUE))
    plot(range(c(w$from,w$to)),c(-ymax,ymax),type="n",xlab="Observation",ylab="Cumulative m",
         main="Observed (black); order-reference 5-95% (blue)")
    abline(h=0,col="grey")
    for (i in blocks) {
      v <- w[i,]; d <- v$signed; x <- c(v$from[1],v$to)
      run <- rle(sign(d)); ends <- cumsum(run$lengths)
      runs[[length(runs)+1]] <- data.frame(focus=name,sign=run$values,pairs=run$lengths,
        from=v$from[ends-run$lengths+1],to=v$to[ends])
      rows[[length(rows)+1]] <- emit(v,k,name,NA)
      lag[[length(lag)+1]] <- serial(v,k,name)
      for (mode in if(name=="reading") c("free","duration_fixed") else "free") {
        j <- j+1L
        r <- reference(d,if(mode=="free") rep(1,nrow(v)) else v$seconds,31000L+j)
        sims[[j]] <- cbind(focus=name,mode=mode,from=v$from[1],to=tail(v$to,1),r$stats)
        if(mode=="free") {
          polygon(c(x,rev(x)),c(r$envelope[,1],rev(r$envelope[,3])),col="#a2c8ed",border=NA)
          matlines(x,r$draws,col="#5188bb55",lty=1)
          lines(x,c(0,cumsum(d)),lwd=2)
        }
      }
    }
    if(name=="reading") {
      for (v in list(subset(w,to<=10420),subset(w,from>=10421))) {
        rows[[length(rows)+1]] <- emit(v,k,"reading_split_sensitivity",NA)
      }
    }
  }
  dev.off()
  # Longest observed sequence per FIT recording: whole-sequence reference.
  for (k in cases) {
    x <- dat[[k]]; bl <- eligible_blocks(x); v <- x[bl[[which.max(lengths(bl))]],]
    j <- j+1L
    r <- reference(v$signed,rep(1,nrow(v)),31000L+j,paths=FALSE)
    sims[[j]] <- cbind(focus=paste0(k,"_longest_sequence"),mode="free",
                       from=v$from[1],to=tail(v$to,1),r$stats)
  }
  numerical <- do.call(rbind,rows)
  for (name in c("lag","sims","fs","runs"))
    write.csv(do.call(rbind,get(name)),file.path(out,paste0(name,".csv")),row.names=FALSE,na="")
  write.csv(numerical,file.path(out,"rows.csv"),row.names=FALSE,na="")
  local <- subset(numerical,kind %in% c("pairs","seconds"))
  coverage <- do.call(rbind,lapply(split(local,list(local$case,local$kind,local$scale),drop=TRUE),
    function(x) data.frame(case=x$case[1],kind=x$kind[1],scale=x$scale[1],windows=nrow(x),
      pairs=sum(x$n),seconds=sum(x$seconds),median_pairs=median(x$n),median_seconds=median(x$seconds),
      median_absolute=median(x$absolute),median_largest_share=median(x$largest_share,na.rm=TRUE))))
  write.csv(coverage,file.path(out,"window_coverage.csv"),row.names=FALSE,na="")
  pdf(file.path(out,"local_scales.pdf"),width=11,height=10)
  par(mfrow=c(4,2),mar=c(3,4,2,1))
  for(k in cases) for(kind in c("pairs","seconds")) {
    x <- local[local$case==k & local$kind==kind,]
    scales <- sort(unique(x$scale))
    group <- function(field) split(x[[field]],x$scale)
    y <- range(c(0,unlist(lapply(c(group("signed"),group("absolute")),
                                function(z) boxplot.stats(z)$stats))))
    boxplot(group("signed"),at=seq_along(scales)-.18,boxwex=.30,ylim=y,
            main=paste(k,kind,"(outliers in tables)"),ylab="Metres",col="steelblue",
            outline=FALSE,xaxt="n")
    boxplot(group("absolute"),at=seq_along(scales)+.18,boxwex=.30,
            col="tan",add=TRUE,axes=FALSE,outline=FALSE)
    axis(1,seq_along(scales),scales)
    legend("topleft",c("signed","absolute"),fill=c("steelblue","tan"),bty="n",cex=.7)
  }
  par(mfrow=c(2,2))
  frows <- subset(numerical,kind %in% names(focuses))
  x <- seq_len(nrow(frows))
  labels <- paste(frows$kind,frows$from,sep=":")
  par(mar=c(10,4,2,1))
  plot(x,frows$switches,ylim=range(c(0,frows$switches,frows$expected_fixed_zero_positions),na.rm=TRUE),
       xaxt="n",xlab="",ylab="Sign changes",pch=16)
  points(x,frows$expected_fixed_zero_positions,pch=1,col="blue")
  axis(1,x,labels,las=2,cex.axis=.6)
  legend("topleft",c("observed","fixed-zero expectation"),pch=c(16,1),col=c("black","blue"),bty="n",cex=.75)
  barplot(rbind(frows$longest_pos,frows$longest_neg),beside=TRUE,names.arg=labels,
          las=2,cex.names=.6,ylab="Longest same-sign run (pairs)",col=c("steelblue","tan"))
  legend("topleft",c("positive","negative"),fill=c("steelblue","tan"),bty="n",cex=.75)
  barplot(frows$largest_share,names.arg=labels,las=2,cex.names=.6,ylab="Largest absolute pair share")
  ll <- subset(do.call(rbind,lag),kind %in% names(focuses) & lag_pairs==1)
  matplot(x,ll[c("signed","absolute","nonzero_sign")],pch=1:3,ylim=c(-1,1),xaxt="n",
          xlab="",ylab="Lag 1 association (pairs)")
  axis(1,x,labels,las=2,cex.axis=.6); abline(h=0,col="grey")
  legend("topleft",c("signed","absolute","sign"),pch=1:3,col=1:3,bty="n",cex=.75)
  dev.off()
  # Same marginals, different order, plus theoretical Bernoulli random walks.
  set.seed(31000L,kind="Mersenne-Twister",sample.kind="Rejection")
  synthetic <- list(balanced_iid=sample(c(-1,1),120,TRUE),
    imbalanced_iid=sample(c(-1,1),120,TRUE,prob=c(.2,.8)),
    clustered=rep(c(1,-1),each=60),alternating=rep(c(1,-1),60),
    skew_zero_mean=sample(c(-1,3),120,TRUE,prob=c(.75,.25)),
    balanced_nonzero_mean=sample(c(-1,3),120,TRUE))
  write.csv(do.call(rbind,lapply(names(synthetic),function(k)
    data.frame(example=k,index=seq_along(synthetic[[k]]),d=synthetic[[k]],C=cumsum(synthetic[[k]])))),
    file.path(out,"synthetic_walks.csv"),row.names=FALSE)
}

if (sys.nframe()==0L) do.call(run_local,as.list(commandArgs(TRUE)))
