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
Saving_Path=paste('/data/cci_radiology/Diffusion_Weighted_Project/Saving_Path/Unadjusted_Data/',Subject,"/",sep="");
Data_Path=paste0("/data/cci_radiology/Diffusion_Weighted_Project/HCP_Data/",Subject,"/",sep="");
Code_Path="/data/cci_radiology/Diffusion_Weighted_Project/Codes/"
#Output_Path=paste("/data/cci_radiology/Diffusion_Weighted_Project/Output_Path/NODDI_EXP2/Adjusted_Poly",Poly,"_Protocols/",sep="")
DATA=fast_readnii(paste(Data_Path,"dwi_data.nii.gz",sep=""))
gc()
################################################################################

#### Loading bvals and bvecs ###################################################
bvals=as.matrix(read.table(paste(Data_Path,"bvals",sep=""), quote="\"", comment.char=""))
bvals <- as.numeric(unlist(bvals))
MAX=max(bvals)
MIN=min(bvals) 
S0_ind=which(bvals==MIN)
bvecs=as.matrix(read.table(paste(Data_Path,"bvecs",sep=""), quote="\"", comment.char=""))
################################################################################


### Resampling given a protocol ################################################
ind30 <- which(bvals!=MIN & bvals<0.4*MAX & bvals>0.3*MAX)
ind60 <- which(bvals!=MIN & bvals<0.7*MAX & bvals>0.6*MAX)
ind90 <- which(bvals!=MIN & bvals > 0.9*MAX)

indC=list()

indC[[1]] <- c(S0_ind,sample(ind30, 60), sample(ind60, 30), sample(ind90, 15))  
indC[[2]] <- c(S0_ind,sample(ind30, 60), sample(ind60, 15), sample(ind90, 30))  
indC[[3]] <- c(S0_ind,sample(ind30, 30), sample(ind60, 60), sample(ind90, 15))  
indC[[4]] <- c(S0_ind,sample(ind30, 30), sample(ind60, 15), sample(ind90, 60))  
indC[[5]] <- c(S0_ind,sample(ind30, 15), sample(ind60, 30), sample(ind90, 60))  
indC[[6]] <- c(S0_ind,sample(ind30, 15), sample(ind60, 60), sample(ind90, 30))  
################################################################################

DATA<-DATA[,,,indC[[PROTOCOL]]]
bvecs<-bvecs[,indC[[PROTOCOL]]]
bvals=bvals[indC[[PROTOCOL]]]-5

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
