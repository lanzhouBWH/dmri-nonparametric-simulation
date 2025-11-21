library(neurobase)
#library(dti)
library(abind)
library(RNiftyReg)
#library(ggBrain)
#library(ggplot2)
#library(egg)
#library(ggridges)

Subject_List=c("100206","100307","100408","100610","101006")
for(index in 1:5){
Subject=Subject_List[index]
Poly=4

Data_Path=paste0("/data/cci_radiology/Diffusion_Weighted_Project/HCP_Data/",Subject,"/",sep="");
#Saving_Path=paste('/data/cci_radiology/Diffusion_Weighted_Project/Saving_Path/Poly',Poly,'_Data/',Subject,"/",sep="");
MetaData_Path="/data/cci_radiology/Diffusion_Weighted_Project/NODDI_EXP2_Multi_Sub/Figures/MetaData/"


PPP <- function (X,Y) {
  if(zz==2){
    RR=tryCatch(t.test(X,Y,paired = TRUE)$p.value, error=function(e) NA)
  }else{
    RR=tryCatch(t.test(X,Y,paired = TRUE)$p.value, error=function(e) NA)
  }
  
  return(RR)
}

#PPP <- function (X,Y) {
#  return(t.test(X[!is.na(X)],Y[!is.na(Y)])$p.value)
#}


T1 <- oro.nifti::readNIfTI(paste(Data_Path,"t1_brain_crop.nii.gz",sep=""), reorient = F)
T1[is.nan(T1)]=0
x=dim(T1)[1];y=dim(T1)[2];z=dim(T1)[3];
T1[1:x,1:y,setdiff(1:z,60)]<-0
T1[T1<=200]<-0
T1[T1>200]<-1
indS93 <- which(T1==1,arr.ind = TRUE)
S93<-T1

Dir=c(paste('/data/cci_radiology/Diffusion_Weighted_Project/Saving_Path/Unadjusted_Data/',Subject,"/",sep=""),
      paste('/data/cci_radiology/Diffusion_Weighted_Project/Saving_Path/Poly',Poly,'_Data/',Subject,"/",sep=""))

Method=c("Unadjusted","Adjusted_Poly4")

ODI_S93_pvalues=data.frame(Protocol=NULL,p.value=NULL,Method=NULL)

for(zz in 1:2){
  
  setwd(Dir[zz])
  load("Protocol_NODDI_Data_S93.Rdata")
  
  Protocol_ERROR_S93_Data=S93*0
  
  if(zz==1){
    NNN=50
  }else{
    NNN=35
  }
  ### White Matter ####
  Across_ODI=array(NA,dim=c(6,nrow(indS93),NNN))
  for(PROTOCOL in 1:6){
    for (v in 1:nrow(indS93)){
      Across_ODI[PROTOCOL,v,]<-Protocol_ODI_S93_Data[PROTOCOL,indS93[v,1],indS93[v,2],indS93[v,3],1:NNN]
    }
  }
  
  Comb=combn(x=1:6, m=2)
  Result_ODI=data.frame(Comb=NULL,p.value=NULL)
  for(cob in 1:ncol(Comb) ){
    ccc=Comb[,cob]
    p.value=sapply(1:nrow(indS93),function(v) PPP(Across_ODI[ccc[1],v,],Across_ODI[ccc[2],v,]))
    temp=data.frame(Comb=paste(ccc[1],"-",ccc[2],sep=""),p.value=p.value,Method=Method[zz])
    Result_ODI=rbind(Result_ODI,temp)
  }
  
  ODI_S93_pvalues=rbind(ODI_S93_pvalues,Result_ODI)
  
}

save(ODI_S93_pvalues,file=paste(MetaData_Path,Subject,"Pvalues.Rdata",sep=""))
}