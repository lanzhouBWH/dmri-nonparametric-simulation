Subject_List=c("100206","100307","100408","100610","101006")
REP_List=1:50
comb=expand.grid(REP_List,Subject_List)

index=as.numeric(Sys.getenv('SLURM_ARRAY_TASK_ID'))

REP=comb[index,1]
Subject=comb[index,2]

set.seed(REP)
PROTOCOL=2
Poly=4
Region='mask_S93'
library(neurobase)
#library(dti)
library(abind)
#library(RNiftyReg)
#setwd("/gpfs/ysm/home/zl527/scratch60")

#### Specifying Directories and Loading Important Data Files ###################
Saving_Path=paste('/data/cci_radiology/Diffusion_Weighted_Project/Saving_Path/Poly',Poly,'_Data/',Subject,"/",sep="");
Data_Path=paste0("/data/cci_radiology/Diffusion_Weighted_Project/HCP_Data/",Subject,"/",sep="");
Code_Path="/data/cci_radiology/Diffusion_Weighted_Project/Codes/"
#Output_Path=paste("/data/cci_radiology/Diffusion_Weighted_Project/Output_Path/NODDI_EXP2/Adjusted_Poly",Poly,"_Protocols/",sep="")
DATA=fast_readnii(paste(Data_Path,"dwi_data.nii.gz",sep=""))
gc()
################################################################################

#### Loading Codes #############################################################
Rcpp::sourceCpp(paste(Code_Path,"multitry1.cpp",sep=""))
source(paste(Code_Path,"DWprocessCrossvali.R",sep=""))
source(paste(Code_Path,"Adjusting.R",sep=""))
gc()
################################################################################


### Adjust Signals #############################################################
List=Adjusting(Data_Path,DATA,Poly,PROTOCOL,REP)
DATA=List[[1]]
bvecs=List[[2]]
bvals=List[[3]]-5
print(bvals)
ZZ=length(bvals)
remove(List)
gc()
################################################################################

### Writing files out ##########################################################
FLAG_NAME=paste('Protocol_',PROTOCOL ,'/',Region,'_Rep_',REP,"/",sep="" );
T1=fast_readnii(paste(Data_Path,"t1_brain_crop.nii.gz",sep=""))
DATA=copyNIfTIHeader(img = T1, arr = DATA)
DATA[is.nan(DATA)]=0
writeNIfTI2(nim=DATA,filename = paste(Saving_Path,FLAG_NAME,"dwi_data.nii",sep=""))
write.table(bvecs, file = paste(Saving_Path,FLAG_NAME,"bvecs.txt",sep=""), sep = " ",row.names = FALSE,col.names = FALSE)
write.table(matrix(bvals,nrow=1), file = paste(Saving_Path,FLAG_NAME,"bvals.txt",sep=""), sep = " ",row.names = FALSE,col.names = FALSE)
################################################################################
T1=fast_readnii(paste(Data_Path,"t1_brain_crop.nii.gz",sep=""))
T1[is.nan(T1)]=0
x=dim(T1)[1];y=dim(T1)[2];z=dim(T1)[3];
T1[1:x,1:y,setdiff(1:z,60)]<-0
T1[T1>0]<-1
writeNIfTI2(nim=T1,filename = paste(Saving_Path,FLAG_NAME,"mask_S93.nii",sep=""))


#T1=fast_readnii(paste(Data_Path,"t1_brain_crop.nii.gz",sep=""))
#T1[is.nan(T1)]=0
#T1[T1>0]<-1
#writeNIfTI2(nim=T1,filename = paste(Saving_Path,FLAG_NAME,"brain_mask.nii",sep=""))
