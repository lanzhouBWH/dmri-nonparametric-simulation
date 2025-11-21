Subject_List=[100206, 100307, 100408, 100610, 101006];
REP_List=1:50;
[X,Y] = meshgrid(Subject_List,REP_List);
index=str2num(getenv('SLURM_ARRAY_TASK_ID'));
REP=Y(index);
Subject=X(index);

rng(REP);
PROTOCOL=2;
Data_Path=append("/data/cci_radiology/Diffusion_Weighted_Project/HCP_Data/",num2str(Subject),'/');
Saving_Path=append('/data/cci_radiology/Diffusion_Weighted_Project/Saving_Path/Unadjusted_Data/',num2str(Subject),'/');
Region='mask_S93';

FLAG_NAME=append('Protocol_',num2str(PROTOCOL) ,'/',Region,'_Rep_',num2str(REP),"/");

%%% Include nifti_matlab and NODDI toolbox in the matlab search path %%%%%
addpath(genpath('/data/cci_radiology/NODDI/niftimatlab/matlab'));
addpath(genpath('/data/cci_radiology/NODDI/NODDI_toolbox_v1.05/NODDI_toolbox_v1.05/'));
addpath(genpath('/data/cci_radiology/Diffusion_Weighted_Project/Matlab_Codes'));
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%%%% Loading bvals and bvecs %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
cd(Data_Path);
bvals=table2array(importfile_bvals('bvals', 1, 1))-5;
MAX=max(bvals);
MIN=min(bvals);
S0_ind=find(bvals==MIN);
bvecs=importfile1_bvecs('bvecs', [1, Inf]);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%



%%% Resampling given a protocol %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ind30 = find(bvals~=MIN & bvals<0.4*MAX & bvals>0.3*MAX);
ind60 = find(bvals~=MIN & bvals<0.7*MAX & bvals>0.6*MAX);
ind90 = find(bvals~=MIN & bvals > 0.9*MAX);

indC= zeros(6,length(S0_ind)+60+30+15);
indC(1,:)= [S0_ind,randsample(ind30, 60), randsample(ind60, 30), randsample(ind90, 15)];
indC(2,:)= [S0_ind,randsample(ind30, 60), randsample(ind60, 15), randsample(ind90, 30)]; 
indC(3,:)= [S0_ind,randsample(ind30, 30), randsample(ind60, 60), randsample(ind90, 15)];
indC(4,:)= [S0_ind,randsample(ind30, 30), randsample(ind60, 15), randsample(ind90, 60)]; 
indC(5,:)= [S0_ind,randsample(ind30, 15), randsample(ind60, 30), randsample(ind90, 60)]; 
indC(6,:)= [S0_ind,randsample(ind30, 15), randsample(ind60, 60), randsample(ind90, 30)]; 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%% Create Temperory Resampled dwi data, bvals and bvecs %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

image=niftiread(append(Data_Path,'dwi_data.nii.gz')); %This will return the image
resample_img=image(:,:,:,indC(PROTOCOL,:));
niftiwrite(resample_img,append(Saving_Path,FLAG_NAME,'dwi_data.nii'));

writematrix(bvals(indC(PROTOCOL,:)),append(Saving_Path,FLAG_NAME,'bvals.txt'),'Delimiter','tab');
writematrix(bvecs(:,indC(PROTOCOL,:)),append(Saving_Path,FLAG_NAME,'bvecs.txt'),'Delimiter','tab');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


T1=niftiread(append(Data_Path,"t1_brain_crop.nii.gz"));
T1(isnan(T1))=0;
[x,y,z]=size(T1);
T1(1:x,1:y,setdiff(1:z,60))=0;
T1(T1>0)=1;
niftiwrite(T1,append(Saving_Path,FLAG_NAME,"mask_S93.nii"));

