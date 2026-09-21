# Copyright (c) 2026 Jaime Yan. Personal noncommercial use only.
# Attribution and citation required; see LICENSE and CITATION.cff.
source("R/clinical_figures.R")
frames<-setNames(lapply(c("subjects","tumor","domains"),function(k)read.csv(paste0("data/",k,".csv"),na.strings="")),c("subjects","tumor","domains"))
checks<-list()
check<-function(name,value){stopifnot(value);checks[[name]]<<-TRUE}
check("Welch known answer",max(abs(welch(c(2,4,6),c(1,3,5))-c(1,-3.533915871055046,5.533915871055046,4)))<1e-9)
bad<-frames;bad$tumor$diameter[bad$tumor$week==0][1]<-0
check("Reject zero baseline",inherits(try(validate_frames(bad),silent=TRUE),"try-error"))
bad<-frames;bad$tumor<-rbind(bad$tumor,bad$tumor[1,])
check("Reject duplicate visit",inherits(try(validate_frames(bad),silent=TRUE),"try-error"))
bad<-frames;bad$domains$score[1]<-101
check("Reject out-of-range radar score",inherits(try(validate_frames(bad),silent=TRUE),"try-error"))
bad<-frames;bad$subjects$milestone[1]<-100
check("Reject impossible swimmer date",inherits(try(validate_frames(bad),silent=TRUE),"try-error"))
bad<-frames;bad$tumor$subject[1]<-"UNKNOWN"
check("Reject unknown subject",inherits(try(validate_frames(bad),silent=TRUE),"try-error"))
x<-prepare_figure("waterfall",frames)
check("Waterfall excludes absent follow-up",nrow(x)==35 && !"S36" %in% x$subject)
g<-frames$tumor[frames$tumor$subject=="S01",];base<-g$diameter[g$week==0]
check("Waterfall independent subject calculation",abs(x$estimate[x$subject=="S01"]-min(100*(g$diameter[g$week>0]/base-1),na.rm=TRUE))<1e-12)
z<-prepare_figure("shift",frames)
check("Shift counts reconcile",all(tapply(z$n,z$arm,sum)==17))
check("Shift percentages reconcile",all(abs(tapply(z$percent,z$arm,sum)-100)<1e-12))
jsonlite::write_json(checks,"outputs/r/fixtures.json",auto_unbox=TRUE,pretty=TRUE)
cat(length(checks),"R fixture and invariant checks passed\n")
