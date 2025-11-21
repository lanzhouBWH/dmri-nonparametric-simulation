library(neurobase)
#library(dti)
library(abind)
library(RNiftyReg)
library(ggBrain)
library(ggplot2)
#library(egg)
library(ggpubr)

Subject_List=c("100206","100307","100408","100610","101006")

for(index in 1:5){
  
  Subject=Subject_List[index]
  Poly=4
  
  Data_Path=paste0("/data/cci_radiology/Diffusion_Weighted_Project/HCP_Data/",Subject,"/",sep="");
  Saving_Path=paste('/data/cci_radiology/Diffusion_Weighted_Project/Saving_Path/Poly',Poly,'_Data/',Subject,"/",sep="");
  MetaData_Path="/data/cci_radiology/Diffusion_Weighted_Project/NODDI_EXP2_Multi_Sub/Figures/MetaData/"
  Figures_Path="/data/cci_radiology/Diffusion_Weighted_Project/NODDI_EXP2_Multi_Sub/Figures/Figure_Output_TIFF/"
  
  S93 <- oro.nifti::readNIfTI(paste(Data_Path,"mask_S93.nii.gz",sep=""), reorient = F)
  zzz <- oro.nifti::readNIfTI(paste(Data_Path,"mask_S93.nii.gz",sep=""), reorient = F)
  T1 <- oro.nifti::readNIfTI(paste(Data_Path,"t1_brain_crop.nii.gz",sep=""), reorient = F)
  T1[is.nan(T1)]=0
  x=dim(T1)[1];y=dim(T1)[2];z=dim(T1)[3];
  T1[1:x,1:y,setdiff(1:z,60)]<-0
  T1[T1<=2]<-0
  T1[T1>2]<-1
  indS93 <- which(T1==1,arr.ind = TRUE)
  S93<-T1
  zzz<-S93
  
  Method=c("Original","Harmonized(Poly4)")
  load(paste(MetaData_Path,Subject,"AbsDiff.Rdata",sep=""))
  
  #### Whole Brain ####
  Brain_Image=list()
  for(Protocol in 1:6){
    
    p1=ggBrain(brains=AbsDiff_ODI_all[[1]][Protocol,,,],mask=zzz,mar=3,mar_ind=60,type='structural')+
      ggtitle(paste(Method[1]) )+   theme(
        legend.text = element_text(size = 15,face = "bold"), 
        legend.title = element_text(size = 15, face = "bold"),
        plot.title = element_text(size = 15, face = "bold")
      )+
      #limits=c(0,1)
      scale_fill_continuous(limits=c(0,0.8),low="yellow", high="red") + theme_black_bg()
    p2=ggBrain(brains=AbsDiff_ODI_all[[2]][Protocol,,,],mask=zzz,mar=3,mar_ind=60,type='structural')+
      ggtitle(paste(Method[2]) )+   theme(
        legend.text = element_text(size = 15,face = "bold"), 
        legend.title = element_text(size = 15, face = "bold"),
        plot.title = element_text(size = 15, face = "bold")
      )+
      #limits=c(0,1)
      scale_fill_continuous(limits=c(0,0.8),low="yellow", high="red") + theme_black_bg()
    Brain_Image[[Protocol]]=ggarrange(p1,p2,nrow=1,ncol=2)
  }
  
  Threshod=seq(0,0.2,0.01)
  input=data.frame(Percentage=NULL,Method=NULL, Threshod=NULL,Protocol=NULL)
  
  
  
  for(Protocol in 1:6){
    TEMP=AbsDiff_ODI_all[[1]][Protocol,,,][which(zzz==1)]
    ttt=data.frame(Abs_Diff=TEMP[!is.na(TEMP)],Method=paste(Method[1]), Protocol=Protocol,Type="Non Harmonized" )
    input=rbind(input,ttt)
    
    TEMP=AbsDiff_ODI_all[[2]][Protocol,,,][which(zzz==1)]
    ttt=data.frame(Abs_Diff=TEMP[!is.na(TEMP)],Method=paste(Method[2]), Protocol=Protocol,Type="Harmonized" )
    input=rbind(input,ttt)
  }
  
  
  for(Protocol in 1:6){
    
    p<-ggplot(input[input$Protocol==Protocol,], aes(sample=Abs_Diff, color=Method)) +
      stat_qq()+theme(
        axis.title.y = element_text(size=15,face = "bold"), 
        axis.title.x = element_text(size = 15,face = "bold"),
        legend.text = element_text(size = 15,face = "bold"), 
        legend.title = element_text(size = 15, face = "bold"),
        plot.title = element_text(size = 15, face = "bold"),
        axis.text.y = element_text(size = 15,face = "bold"),
        axis.text.x = element_text(size = 15,face = "bold"),
        legend.position="bottom",legend.direction="horizontal",
        legend.key.width = unit(2, "cm")
      )+ylab("Absolute Difference")+xlab("Quantiles")+
      scale_x_continuous(breaks = (c(-4,-2,0,2,4)), labels = round(pnorm(c(-4,-2,0,2,4)),2) )+
      theme(legend.position = "bottom")+
      guides(color = guide_legend(direction = "horizontal"))
    
    all=ggarrange(p,
                  Brain_Image[[Protocol]],
                  nrow = 2
    )
    
    zz=(annotate_figure(all, top = text_grob(paste("Protocol", Protocol) , 
                                             color = "red", face = "bold", size = 15)))
    
    ggsave(paste(Figures_Path, "abs_diff/",Subject,"/Experiment2-Whole-AbsoluteDiff_P",Protocol,".tiff",sep=""),
           zz, width = 20, height = 20, units = "cm")
  }
  
  
}
