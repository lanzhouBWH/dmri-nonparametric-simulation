library(neurobase)
#library(dti)
library(abind)
library(RNiftyReg)
#library(ggBrain)
#library(ggplot2)
#library(egg)
#library(ggridges)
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
  
  T1 <- oro.nifti::readNIfTI(paste(Data_Path,"t1_brain_crop.nii.gz",sep=""), reorient = F)
  T1[is.nan(T1)]=0
  x=dim(T1)[1];y=dim(T1)[2];z=dim(T1)[3];
  T1[1:x,1:y,setdiff(1:z,60)]<-0
  T1[T1<=2]<-0
  T1[T1>2]<-1
  indS93 <- which(T1==1,arr.ind = TRUE)
  S93<-T1
  
  
  ### Directories of methods ###############################
  Dir=c(paste('/data/cci_radiology/Diffusion_Weighted_Project/Saving_Path/Unadjusted_Data/',Subject,"/",sep=""),
        paste('/data/cci_radiology/Diffusion_Weighted_Project/Saving_Path/Poly',Poly,'_Data/',Subject,"/",sep=""))
  Method=c("Unadjusted","Adjusted_Poly4")
  #########################################################
  
  
  #### Loading the results of full image
  PATH1=paste0(Data_Path,"/AMICO/NODDI/")
  ODI_Full=oro.nifti::readNIfTI(paste(PATH1,"fit_ODI.nii.gz",sep=""), reorient = F)
  #########################################################
  
  Protocol_ERROR_S93_Data=S93*0
  size=dim(Protocol_ERROR_S93_Data)
  
  ########## ODI AbsDiff ##################################
  cat("ODI AbsDiff")
  AbsDiff_ODI_all=list()
  for(zz in 1:2){
    setwd(Dir[zz])
    load("Protocol_NODDI_Data_S93.Rdata")
    ### White Matter ####
    AbsDiff_ODI=array(NA,dim=c(6,size[1],size[2],size[3]))
    for(PROTOCOL in 1:6){
      for (v in 1:nrow(indS93)){
        AbsDiff_ODI[PROTOCOL,indS93[v,1],indS93[v,2],indS93[v,3]]<-mean(abs(ODI_Full[indS93[v,1],indS93[v,2],indS93[v,3]]-
                                                                              (Protocol_ODI_S93_Data[PROTOCOL,indS93[v,1],indS93[v,2],indS93[v,3],])),na.rm = TRUE)
      }
    }
    AbsDiff_ODI_all[[zz]]<-AbsDiff_ODI
  }
  #########################################################
  
  
  save(AbsDiff_ODI_all,
       file=paste(MetaData_Path,Subject,"AbsDiff.Rdata",sep="")
  )
  
}






