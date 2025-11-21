library(neurobase)
#library(dti)
library(abind)
library(RNiftyReg)
library(ggBrain)
library(ggplot2)
#library(egg)
library(ggpubr)
#library(officer)
#library(rvg)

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
  T1[T1<=200]<-0
  T1[T1>200]<-1
  indS93 <- which(T1==1,arr.ind = TRUE)
  S93<-T1
  
  load(paste(MetaData_Path,Subject,"Pvalues.Rdata",sep=""))
  Brain_Image=list()
  text_size=8
  Comb=combn(x=1:6, m=2)
  for(i in 1:15){
    #### Comparison 1-3 ####
    ###ODI
    T1=T1*NA
    TEMP=ODI_S93_pvalues$p.value[ODI_S93_pvalues$Comb==paste(Comb[1,i],"-",Comb[2,i],sep="") & ODI_S93_pvalues$Method=="Unadjusted"]
    T1[indS93]<-TEMP
    T1[T1>=0.05]=NA;
    Unadj<--log(T1)
    p1=ggBrain(template = ODI,brains=Unadj,mask=zzz,mar=3,mar_ind=60,type='structural')+ggtitle(paste('Original'))+scale_fill_continuous(limits = c(0, 120),low="yellow", high="red") + theme_black_bg()+theme(plot.title = element_text(size = text_size, face = "bold"))+
      theme(
        legend.text = element_text(size = 15,face = "bold"), 
        legend.title = element_text(size = 15, face = "bold"),
        plot.title = element_text(size = 15, face = "bold")
      )
    
    
    T1=T1*NA
    TEMP=ODI_S93_pvalues$p.value[ODI_S93_pvalues$Comb==paste(Comb[1,i],"-",Comb[2,i],sep="")& ODI_S93_pvalues$Method=="Adjusted_Poly4"]
    T1[indS93]<-TEMP
    T1[T1>=0.05]=NA
    Poly4<--log(T1)
    p4=ggBrain(template = ODI,brains=Poly4,mask=zzz,mar=3,mar_ind=60,type='structural')+ggtitle(paste('Harmonized(Poly4)'))+scale_fill_continuous(limits = c(0, 120),low="yellow", high="red") + theme_black_bg()+theme(plot.title = element_text(size = text_size, face = "bold"))+
      theme(
        legend.text = element_text(size = 15,face = "bold"), 
        legend.title = element_text(size = 15, face = "bold"),
        plot.title = element_text(size = 15, face = "bold")
      )
    
    Brain_Image[[i]]=ggarrange(p1,p4,nrow=1,ncol=2)
    
  }
  
  
  
  
  
  
  Threshod=c(5*10^(-2),5*10^(-3),5*10^(-4),5*10^(-5))
  input=data.frame(Percentage=NULL,Method=NULL, Threshod=NULL,Comparison=NULL)
  
  
  
  for(i in 1:15){
    for(hold in Threshod ){
      #### Comparison 1-3 ####
      ###ODI
      TEMP=ODI_S93_pvalues$p.value[ODI_S93_pvalues$Comb==paste(Comb[1,i],"-",Comb[2,i],sep="") & ODI_S93_pvalues$Method=="Unadjusted"]
      ttt=data.frame(No_Different_Voxel=sum(TEMP<hold,na.rm = TRUE),Method="Original", Threshod=hold,Comparison=paste(Comb[1,i],"vs",Comb[2,i]),Type="Non Harmonized" )
      input=rbind(input,ttt)
      
      #TEMP=ODI_S93_pvalues$p.value[ODI_S93_pvalues$Comb==paste(Comb[1,i],"-",Comb[2,i],sep="")& ODI_S93_pvalues$Method=="Adjusted_Poly2"]
      #ttt=data.frame(No_Different_Voxel=sum(TEMP>hold,na.rm = TRUE),Method="'Harmonized (Poly2)'", Threshod=hold,Comparison=paste(Comb[1,i],"vs",Comb[2,i]),Type="Harmonized")
      #input=rbind(input,ttt)
      
      #TEMP=ODI_S93_pvalues$p.value[ODI_S93_pvalues$Comb==paste(Comb[1,i],"-",Comb[2,i],sep="")& ODI_S93_pvalues$Method=="Adjusted_Poly3"]
      #ttt=data.frame(No_Different_Voxel=sum(TEMP>hold,na.rm = TRUE),Method="'Harmonized (Poly3)'", Threshod=hold,Comparison=paste(Comb[1,i],"vs",Comb[2,i]),Type="Harmonized")
      #input=rbind(input,ttt)
      
      TEMP=ODI_S93_pvalues$p.value[ODI_S93_pvalues$Comb==paste(Comb[1,i],"-",Comb[2,i],sep="")& ODI_S93_pvalues$Method=="Adjusted_Poly4"]
      ttt=data.frame(No_Different_Voxel=sum(TEMP<hold,na.rm = TRUE),Method="Harmonized(Poly4)", Threshod=hold,Comparison=paste(Comb[1,i],"vs",Comb[2,i]),Type="Harmonized")
      input=rbind(input,ttt)
      
    }
    
  }
  
  input$Threshod_Num=input$Threshod
  input$Threshod<-factor(input$Threshod, levels=unique(input$Threshod_Num), labels= paste0("-log","(",  "5E","-","0",2:5   ,")") )
  
  
  
  p<-ggplot(input[input$Comparison=="1 vs 2",], aes(x=Threshod, y=No_Different_Voxel, group=Method)) +
    geom_line(aes(color=Method,linetype=Method ))+
    geom_point(aes(color=Method))
  
  ### Visualize them 
  
  #pdf(paste(Figures_Path, "Experiment1-Pvalues.pdf",sep=""),paper = "a4r",width=10,height=7)
  
  #doc <- read_pptx()
  for(i in 1:15){
    
    p<-ggplot(input[input$Comparison==paste(Comb[1,i],"vs",Comb[2,i]),], aes(x=Threshod, y=No_Different_Voxel, group=Method)) +
      geom_line(aes(color=Method))+
      geom_point(aes(color=Method))+theme(
        axis.title.y = element_text(size=15,face = "bold"), 
        axis.title.x = element_text(size = 15,face = "bold"),
        legend.text = element_text(size = 15,face = "bold"), 
        legend.title = element_text(size = 15, face = "bold"),
        plot.title = element_text(size = 15, face = "bold"),
        axis.text.y = element_text(size = 15,face = "bold"),
        axis.text.x = element_text(size = 15,face = "bold"),
        legend.position="bottom",legend.direction="horizontal",
        legend.key.width = unit(2, "cm"), legend.text.align = 0
      )+ylab("# Different Voxels")+xlab("Threshold for -log(p-values)")+
      theme(legend.position = "bottom")+
      guides(color = guide_legend(direction = "horizontal"))
    
    Brain_Image[[i]]
    
    all=ggarrange(p,
                  Brain_Image[[i]],
                  nrow = 2
    )
    
    zz=(annotate_figure(all, top = text_grob(paste("Protocol", Comb[1,i],"vs",Comb[2,i]) , 
                                             color = "red", face = "bold", size = 15)))
    
    
    ggsave(paste(Figures_Path, "pvalue/",Subject,"/Experiment2-Pvalues_Comparison",i,".tiff",sep=""),
           zz, width = 20, height = 20, units = "cm")
    
    # myplot <- dml(code = show(zz),bg = "white")
    # doc <- add_slide(doc, "Blank")
    # doc <- ph_with(doc, myplot, location =ph_location_fullsize())
    #                  #)
  }
  
  #print(doc, target = paste(Figures_Path, "Experiment2-Pvalues.pptx",sep=""))
  #dev.off()
  
}