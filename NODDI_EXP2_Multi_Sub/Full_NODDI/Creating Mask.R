Subject_List=c("100206","100307","100408","100610","101006")

for(Subject in Subject_List){
Data_Path=paste0("/data/cci_radiology/Diffusion_Weighted_Project/HCP_Data/",Subject,"/",sep="");

T1=fast_readnii(paste(Data_Path,"t1_brain_crop.nii.gz",sep=""))
T1[is.nan(T1)]=0
x=dim(T1)[1];y=dim(T1)[2];z=dim(T1)[3];
T1[1:x,1:y,setdiff(1:z,60)]<-0
T1[T1>0]<-1
writeNIfTI2(nim=T1,filename = paste(Data_Path,"mask_S93.nii",sep=""))
}