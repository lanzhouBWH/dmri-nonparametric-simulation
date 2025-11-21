library(neurobase)
library(abind)
library(RNiftyReg)
#Poly=3
Region='mask_S93'
Subject_List=c("100206","100307","100408","100610","101006")

for(index in 1:5){
  
  Subject=Subject_List[index]
  
  #### Specifying Directories and Loading Important Data Files ###################
  Saving_Path=paste('/data/cci_radiology/Diffusion_Weighted_Project/Saving_Path/Unadjusted_Data/',Subject,"/",sep="");
  Data_Path=paste0("/data/cci_radiology/Diffusion_Weighted_Project/HCP_Data/",Subject,"/",sep="");
  ################################################################################
  
  T1=fast_readnii(paste(Data_Path,"t1_brain_crop.nii.gz",sep=""))
  x=dim(T1)[1];y=dim(T1)[2];z=dim(T1)[3];
  #### ODI
  Protocol_ODI_S93_Data=array(NA,c(6,x,y,z,50))
  
  
  
  for(PROTOCOL in 1:6){
    for(REP in 1:50){
      ODI=NULL
      FLAG_NAME=paste('Protocol_',PROTOCOL ,'/',Region,'_Rep_',REP,"/",sep="" );
      ODI<-oro.nifti::readNIfTI(paste0(Saving_Path,FLAG_NAME,"AMICO/NODDI/fit_ODI.nii.gz"), reorient = F)
      Protocol_ODI_S93_Data[PROTOCOL, , , ,REP]<-ODI
    }
  }
  
  save(Protocol_ODI_S93_Data,
       file=paste(Saving_Path,"Protocol_NODDI_Data_S93.Rdata",sep=""))
  
  
}

