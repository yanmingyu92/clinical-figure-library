# Copyright (c) 2026 Jaime Yan. Personal noncommercial use only.
# Attribution and citation required; see LICENSE and CITATION.cff.
# Run from repository root with Rscript --vanilla examples/waterfall.R.
source("R/clinical_figures.R")
frames<-setNames(lapply(c("subjects","tumor","domains"),function(k)read.csv(paste0("data/",k,".csv"),na.strings="")),c("subjects","tumor","domains"))
result<-prepare_figure("waterfall",frames)
p<-draw_figure("waterfall",result)
dir.create("outputs",showWarnings=FALSE)
svg("outputs/example-waterfall-r.svg",width=11,height=7);print(p);dev.off()
