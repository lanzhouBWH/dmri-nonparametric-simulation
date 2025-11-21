library(neurobase)
library(dti)
library(abind)
library(RNiftyReg)
Poly=3
Data_Path="/gpfs/ysm/home/zl527/Diffusion_Weighted_Project/Data/"
Output_Path=paste("/gpfs/ysm/home/zl527/project/Diffusion_Weighted_Project/NODDI_EXP2/Adjusted_Poly",Poly,"_Protocols/",sep="")

gm  <- oro.nifti::readNIfTI(paste(Data_Path,"mask_gm.nii.gz",sep=""), reorient = F)
wm  <- oro.nifti::readNIfTI(paste(Data_Path,"mask_wm.nii.gz",sep=""), reorient = F)
csf <- oro.nifti::readNIfTI(paste(Data_Path,"mask_csf.nii.gz",sep=""), reorient = F)

indgm  <- which(gm==1)
indwm  <- which(wm==1)
indcsf <- which(csf==1)



#### ODI
Protocol_ODI_S93_Data=array(NA,c(6,119,152,111,50))


for(PROTOCOL in 1:6){
  for(REP in 1:50){
    ODI=NULL
    try(
      ODI<-oro.nifti::readNIfTI(paste(Output_Path,"Protocol_",PROTOCOL,"_mask_S93.hdr_Rep_",REP,"_odi.nii",sep=""), reorient = F)
      ,TRUE)
    if(!is.null(ODI)){
      Protocol_ODI_S93_Data[PROTOCOL, , , ,REP]<-ODI
    }
  }
}




#### FISO
Protocol_FISO_S93_Data=array(NA,c(6,119,152,111,50))


for(PROTOCOL in 1:6){
  for(REP in 1:50){
    FISO=NULL
    try(
      FISO<-oro.nifti::readNIfTI(paste(Output_Path,"Protocol_",PROTOCOL,"_mask_S93.hdr_Rep_",REP,"_fiso.nii",sep=""), reorient = F)
      ,TRUE)
    if(!is.null(FISO)){
      Protocol_FISO_S93_Data[PROTOCOL, , , ,REP]<-FISO
    }
  }
}




#### FICVF
Protocol_FICVF_S93_Data=array(NA,c(6,119,152,111,50))


for(PROTOCOL in 1:6){
  for(REP in 1:50){
    FICVF=NULL
    try(
      FICVF<-oro.nifti::readNIfTI(paste(Output_Path,"Protocol_",PROTOCOL,"_mask_S93.hdr_Rep_",REP,"_ficvf.nii",sep=""), reorient = F)
      ,TRUE)
    if(!is.null(FICVF)){
      Protocol_FICVF_S93_Data[PROTOCOL, , , ,REP]<-FICVF
    }
  }
}


#### Error
Protocol_ERROR_S93_Data=array(NA,c(6,119,152,111,50))


for(PROTOCOL in 1:6){
  for(REP in 1:50){
    ERROR=NULL
    try(
      ERROR<-oro.nifti::readNIfTI(paste(Output_Path,"Protocol_",PROTOCOL,"_mask_S93.hdr_Rep_",REP,"_error_code.nii",sep=""), reorient = F)
      ,TRUE)
    if(!is.null(ERROR)){
      Protocol_ERROR_S93_Data[PROTOCOL, , , ,REP]<-ERROR
    }
  }
}





save(Protocol_ODI_S93_Data,
     Protocol_FISO_S93_Data,
     Protocol_FICVF_S93_Data,
     Protocol_ERROR_S93_Data,
     file=paste(Output_Path,"Protocol_NODDI_Data_S93.Rdata",sep=""))



