# Copyright (c) 2026 Jaime Yan. Personal noncommercial use only.
# Attribution and citation required; see LICENSE and CITATION.cff.
# Execute the R implementation independently of Python results.
source("R/clinical_figures.R")
frames<-setNames(lapply(c("subjects","tumor","domains"),function(k)read.csv(paste0("data/",k,".csv"),na.strings="",stringsAsFactors=FALSE)),c("subjects","tumor","domains"))
out<-"outputs/r";dir.create(out,recursive=TRUE,showWarnings=FALSE)
options(digits=17)
for(kind in kinds) {
  result<-prepare_figure(kind,frames)
  write.csv(result,file.path(out,paste0(kind,".csv")),row.names=FALSE,na="")
  jsonlite::write_json(result,file.path(out,paste0(kind,".json")),dataframe="rows",na="null",digits=16,pretty=TRUE)
  p<-draw_figure(kind,result)
  # Base SVG device uses installed Cairo; no svglite installation is needed.
  svg(file.path(out,paste0(kind,".svg")),width=11,height=7);print(p);dev.off()
  png(file.path(out,paste0(kind,".png")),width=1760,height=1120,res=160);print(p);dev.off()
  pdf(file.path(out,paste0(kind,".pdf")),width=11,height=7);print(p);dev.off()
  cat("PASS R",kind,":",nrow(result),"computed rows; SVG PNG PDF\n")
}
jsonlite::write_json(list(R=R.version.string,packages=list(ggplot2=as.character(packageVersion("ggplot2")),jsonlite=as.character(packageVersion("jsonlite")))),file.path(out,"environment.json"),auto_unbox=TRUE,pretty=TRUE)
if(!is.null(warnings())) print(warnings())
