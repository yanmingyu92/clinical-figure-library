# Copyright (c) 2026 Jaime Yan. Personal noncommercial use only.
# Attribution and citation required; see LICENSE and CITATION.cff.
# Explicit figure contracts; functions return editable ggplot objects.
library(ggplot2)
arms <- c("Reference", "Investigational")
palette <- c(Reference="#0072B2", Investigational="#D55E00")
domains <- c("Fatigue", "Pain", "Sleep", "Appetite", "Mobility")
kinds <- c("waterfall", "forest", "radar", "swimmer", "spider", "shift")
titles <- setNames(c("Every participant. One best observed change.",
  "Effects in context, with uncertainty.", "A profile across five symptom domains.",
  "Follow-up, one participant at a time.", "The trajectory behind the best change.",
  "From baseline category to week 12."), kinds)

validate_frames <- function(frames) {
  s <- frames$subjects; d <- frames$tumor; q <- frames$domains
  for (entry in list(list(s,"subject"),list(d,c("subject","week")),list(q,c("subject","domain","week")))) {
    keys <- entry[[1]][entry[[2]]]
    if (anyNA(keys) || anyDuplicated(keys)) stop("Missing or duplicate key")
  }
  if (!setequal(s$arm,arms) || !all(s$sex %in% c("F","M")) || anyNA(s$age)) stop("Invalid arm, sex or age")
  if (!all(d$subject %in% s$subject) || !all(q$subject %in% s$subject)) stop("Unknown subject")
  if (!setequal(d$subject,s$subject) || !all(vapply(split(d$week,d$subject),function(x) setequal(x,c(0,4,8,12)),logical(1)))) stop("Invalid tumor schedule")
  if (!setequal(q$domain,domains) || nrow(q)!=nrow(s)*10 || !all(vapply(split(q$week,interaction(q$subject,q$domain,drop=TRUE)),function(x) setequal(x,c(0,12)),logical(1)))) stop("Invalid domain schedule")
  b <- d$diameter[d$week==0]
  if (anyNA(b) || any(b<=0) || any(d$diameter<=0,na.rm=TRUE)) stop("Diameter and baseline must be positive")
  if (any(q$score<0 | q$score>100,na.rm=TRUE)) stop("Score outside fixed 0-100 scale")
  if (anyNA(s[c("followup","milestone","ongoing")]) || any(s$followup<s$milestone | s$milestone<0) || !all(s$ongoing %in% c(0,1))) stop("Impossible follow-up dates")
  invisible(TRUE)
}

welch <- function(a,b) {
  if (min(length(a),length(b))<2) stop("Welch interval needs two complete pairs per arm")
  fit <- t.test(a,b,var.equal=FALSE,conf.level=.95)
  c(estimate=mean(a)-mean(b),lower=unname(fit$conf.int[1]),upper=unname(fit$conf.int[2]),df=unname(fit$parameter))
}

prepare_figure <- function(kind,frames) {
  validate_frames(frames)
  if (!kind %in% kinds) stop("Unknown figure kind")
  s <- frames$subjects; d <- merge(frames$tumor,s[c("subject","arm")],by="subject"); q <- frames$domains
  b <- d[d$week==0,]; d$change <- 100*(d$diameter/b$diameter[match(d$subject,b$subject)]-1)
  if (kind=="waterfall") {
    rows <- lapply(split(d[d$week>0,],d$subject[d$week>0]),function(g) {
      x <- g$change[!is.na(g$change)]; if (!length(x)) return(NULL)
      data.frame(subject=g$subject[1],arm=g$arm[1],estimate=min(x),n=length(x))
    })
    out <- do.call(rbind,rows); out <- out[order(out$estimate,out$subject),];out$rank <- seq_len(nrow(out));rownames(out)<-NULL;return(out)
  }
  if (kind=="spider") {
    d$visit_n <- ave(d$change,interaction(d$arm,d$week),FUN=function(x)sum(!is.na(x)))
    return(d[order(d$subject,d$week),c("subject","arm","week","diameter","change","visit_n")])
  }
  if (kind=="swimmer") {
    out <- s[order(s$arm,-s$followup,s$subject),c("subject","arm","followup","milestone","ongoing")]
    out$rank <- seq_len(nrow(out));return(out)
  }
  if (kind=="radar") {
    q <- merge(q[q$week==12,],s[c("subject","arm")],by="subject")
    out <- do.call(rbind,lapply(sort(arms),function(arm) do.call(rbind,lapply(seq_along(domains),function(i) {
      g <- q[q$arm==arm & q$domain==domains[i],];x<-g$score[!is.na(g$score)]
      data.frame(arm=arm,domain=domains[i],estimate=if(length(x))mean(x) else NA_real_,n=length(x),missing=nrow(g)-length(x),axis_order=i)
    }))));rownames(out)<-NULL;return(out)
  }
  if (kind=="forest") {
    q<-q[q$domain=="Fatigue",];a<-q[q$week==0,c("subject","score")];b<-q[q$week==12,c("subject","score")]
    g<-merge(s,merge(a,b,by="subject",suffixes=c(".base",".post")),by="subject")
    g$change<-g$score.post-g$score.base;g<-g[!is.na(g$change),]
    groups<-list(Overall=g,Female=g[g$sex=="F",],Male=g[g$sex=="M",],`Age <65`=g[g$age<65,],`Age >=65`=g[g$age>=65,])
    out<-do.call(rbind,lapply(seq_along(groups),function(i){
      z<-groups[[i]];a<-z$change[z$arm=="Investigational"];b<-z$change[z$arm=="Reference"];w<-welch(a,b)
      data.frame(subgroup=names(groups)[i],rank=i,n_reference=length(b),n_investigational=length(a),estimate=w[[1]],lower=w[[2]],upper=w[[3]],df=w[[4]])
    }));rownames(out)<-NULL;return(out)
  }
  if (kind=="shift") {
    catg<-function(x) ifelse(x<.5,"L",ifelse(x<=1,"N","H"))
    out<-do.call(rbind,lapply(arms,function(arm) {
      g<-s[s$arm==arm & complete.cases(s[c("alt_baseline","alt_week12")]),];lev<-c("L","N","H")
      do.call(rbind,lapply(1:3,function(i) do.call(rbind,lapply(1:3,function(j){
        n<-sum(catg(g$alt_baseline)==lev[i] & catg(g$alt_week12)==lev[j])
        data.frame(arm=arm,baseline=lev[i],week12=lev[j],n=n,denominator=nrow(g),percent=if(nrow(g))100*n/nrow(g) else NA_real_,row=i,column=j)
      }))))
    }));rownames(out)<-NULL;return(out)
  }
}

theme_clinical <- function() {
  theme_minimal(base_size=11,base_family="sans") + theme(
    plot.background=element_rect(fill="#FFFEFA",colour=NA),panel.background=element_rect(fill="#FFFEFA",colour=NA),
    panel.grid.minor=element_blank(),panel.grid.major=element_line(colour="#E5E1D9",linewidth=.3),
    plot.title=element_text(size=19,face="bold",colour="#292724",margin=margin(b=10)),
    plot.subtitle=element_text(size=10,colour="#69635B",margin=margin(b=18)),
    plot.caption=element_text(size=8,colour="#69635B",hjust=0,margin=margin(t=20)),
    axis.text=element_text(colour="#57534E"),axis.title=element_text(colour="#423F3B"),
    plot.title.position="plot",plot.caption.position="plot",legend.position="bottom",legend.title=element_blank(),
    plot.margin=margin(22,28,20,24),strip.text=element_text(face="bold",margin=margin(b=12)))
}

draw_figure <- function(kind,data) {
  d<-data;subtitle<-"";note<-""
  if(kind=="waterfall") {
    d$subject<-factor(d$subject,levels=d$subject)
    p<-ggplot(d,aes(subject,estimate,fill=arm))+geom_col(width=.8)+
      geom_hline(yintercept=c(-30,20),linetype="dashed",colour="#827C73",linewidth=.35)+
      geom_hline(yintercept=0,colour="#827C73",linewidth=.35)+
      labs(x="Participants ranked by best observed change",y="Best observed diameter change (%)")+
      theme(axis.text.x=element_text(angle=90,hjust=1,size=8),panel.grid.major.x=element_blank())
    subtitle<-paste(nrow(d),"evaluable participants | ordered individual changes | lower is favorable")
    note<-"Dashed -30% / +20% guides are not confirmed RECIST response categories."
  } else if(kind=="forest") {
    d$label<-paste0(d$subgroup,"   ",d$n_reference,"/",d$n_investigational)
    d$label<-factor(d$label,levels=rev(d$label));hi<-max(d$upper);lo<-min(d$lower);span<-hi-lo
    d$interval<-sprintf("%.2f [%.2f, %.2f]",d$estimate,d$lower,d$upper)
    p<-ggplot(d,aes(estimate,label))+geom_vline(xintercept=0,linetype="dashed",colour="#827C73")+
      geom_errorbar(aes(xmin=lower,xmax=upper),orientation="y",width=.16,colour=palette[[2]])+
      geom_point(shape=18,size=3.5,colour=palette[[2]])+
      geom_text(aes(x=max(0,hi)+.12*span,label=interval),hjust=0,size=3.2)+
      scale_x_continuous(limits=c(lo-.05*span,max(0,hi)+.9*span),breaks=pretty(c(lo,max(0,hi)),5))+
      labs(x="Mean difference (points): Investigational minus Reference",y="Subgroup | n Ref/Inv")+
      theme(panel.grid.major.y=element_blank())
    subtitle<-"Week-12 Fatigue change | complete pairs | Welch t 95% CI | lower favors Investigational"
    note<-"Exploratory, overlapping subgroups. No interaction test or multiplicity adjustment."
  } else if(kind=="radar") {
    # Cartesian coordinates make fixed-radius axes explicit and avoid hidden scale clipping.
    angles<-pi/2-2*pi*(0:4)/5;d$x<-d$estimate*cos(angles[d$axis_order]);d$y<-d$estimate*sin(angles[d$axis_order])
    grid<-do.call(rbind,lapply(c(25,50,75,100),function(r)data.frame(r=r,x=r*cos(c(angles,angles[1])),y=r*sin(c(angles,angles[1])))))
    spokes<-data.frame(x=100*cos(angles),y=100*sin(angles),label=domains,lx=117*cos(angles),ly=117*sin(angles))
    p<-ggplot()+geom_path(data=grid,aes(x,y,group=r),colour="#D8D4CC",linewidth=.35)+
      geom_segment(data=spokes,aes(x=0,y=0,xend=x,yend=y),colour="#D8D4CC",linewidth=.35)+
      geom_polygon(data=d,aes(x,y,group=arm,fill=arm),alpha=.065)+
      geom_polygon(data=d,aes(x,y,group=arm,colour=arm,linetype=arm),fill=NA,linewidth=.8)+
      geom_point(data=d,aes(x,y,colour=arm,shape=arm),size=2)+
      geom_text(data=spokes,aes(lx,ly,label=label),size=3.7)+
      annotate("text",x=8,y=c(25,50,75,100),label=c("25","50","75","100"),size=3,colour="#69635B")+
      coord_equal(xlim=c(-135,135),ylim=c(-115,130))+labs(x=NULL,y=NULL)+
      theme(axis.text=element_blank(),axis.ticks=element_blank(),panel.grid=element_blank(),panel.grid.major=element_blank())
    subtitle<-"Week 12 observed means | fixed 0-100 axes | higher is worse on every axis"
    note<-"Different spokes can have different n. Compare values, not polygon area."
  } else if(kind=="swimmer") {
    d$subject<-factor(d$subject,levels=rev(d$subject))
    p<-ggplot(d,aes(y=subject,colour=arm))+
      geom_segment(aes(x=0,xend=followup,yend=subject),linewidth=3.3,alpha=.8)+
      geom_point(aes(x=milestone,shape="Assessment"),fill="#FFFEFA",colour="#292724",size=2)+
      geom_point(data=d[d$ongoing==1,],aes(x=followup,shape="Ongoing at cutoff"),size=3)+
      scale_shape_manual(values=c(Assessment=23,`Ongoing at cutoff`=62))+
      scale_x_continuous(limits=c(0,max(d$followup)+2),expand=expansion(mult=c(0,.01)))+
      labs(x="Observed follow-up (weeks)",y=NULL)+theme(axis.text.y=element_text(size=7),panel.grid.major.y=element_blank())
    subtitle<-paste(nrow(d),"participants | sorted within arm by duration | explicit event key")
    note<-"Assessment does not indicate response. Ongoing arrows do not extrapolate."
  } else if(kind=="spider") {
    # Explicit segments prevent geom_line from joining across missing internal visits.
    segments<-do.call(rbind,lapply(split(d,d$subject),function(g){
      g<-g[order(g$week),];g$next_week<-c(g$week[-1],NA);g$next_change<-c(g$change[-1],NA);g
    }))
    p<-ggplot(d,aes(week,change,colour=arm,linetype=arm))+
      geom_segment(data=segments,aes(xend=next_week,yend=next_change),alpha=.55,linewidth=.4,na.rm=TRUE)+
      geom_point(alpha=.65,size=.9,na.rm=TRUE)+geom_hline(yintercept=0,colour="#827C73",linewidth=.3)+
      scale_x_continuous(breaks=c(0,4,8,12))+labs(x="Scheduled visit (weeks)",y="Diameter change from baseline (%)")
    subtitle<-"Individual observed trajectories | one line per participant | no fitted population trend"
    note<-"Missing visits break lines. Visit-specific observed n are available in the table."
  } else if(kind=="shift") {
    d$panel<-paste0(d$arm," | paired n=",d$denominator)
    d$panel<-factor(d$panel,levels=unique(d$panel))
    p<-ggplot(d,aes(column,row,fill=percent))+geom_tile(colour="#FFFEFA",linewidth=1)+
      geom_text(aes(label=sprintf("%d\n%.1f%%",n,percent)),size=4)+facet_wrap(~panel,nrow=1)+
      scale_x_continuous(breaks=1:3,labels=c("Low","Normal","High"),expand=expansion(add=.5))+
      scale_y_reverse(breaks=1:3,labels=c("Low","Normal","High"),expand=expansion(add=.5))+
      scale_fill_gradient(low="#F7FBFF",high="#08519C",limits=c(0,100),guide="none")+coord_equal()+
      labs(x="Week-12 category",y="Baseline category")+theme(panel.grid=element_blank(),panel.grid.major=element_blank())
    subtitle<-"ALT / ULN | Low <0.5; Normal 0.5-1; High >1 | count and % of paired arm n"
    note<-"Missing pairs excluded. Color scale fixed at 0-100%. Thresholds are illustrative."
  } else stop("Unknown figure kind")
  # Apply the common theme first; retain plot-specific theme overrides.
  local_theme<-p$theme;p<-p+theme_clinical()+local_theme
  p<-p+labs(title=titles[[kind]],subtitle=subtitle,caption=paste("SYNTHETIC TEACHING DATA |",note,"\nJaime Yan | Clinical Figure Library v0.1.0 | Personal noncommercial use | Cite the repository"))
  if(kind %in% c("radar","swimmer","spider"))p<-p+scale_colour_manual(values=palette,breaks=arms)
  if(kind %in% c("radar","waterfall"))p<-p+scale_fill_manual(values=palette,breaks=arms)
  if(kind %in% c("radar","spider"))p<-p+scale_linetype_manual(values=c(Reference="solid",Investigational="dashed"),breaks=arms)
  if(kind=="radar")p<-p+scale_shape_manual(values=c(Reference=16,Investigational=15),breaks=arms)
  p
}
