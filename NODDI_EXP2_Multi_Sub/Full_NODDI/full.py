### Import Packages ############################################################
import amico
import os
import array as arr
import numpy as np
import string
import shutil
################################################################################

Index=int(os.getenv('SLURM_ARRAY_TASK_ID'))-1
Subject_List=[100206, 100307, 100408, 100610, 101006];
Subject=Subject_List[Index];

Data_Path='/data/cci_radiology/Diffusion_Weighted_Project/HCP_Data/'+str(Subject)+'/';

FLAG_NAME=''
### Run the 'st' Codes ##############################################################
amico.util.fsl2scheme(Data_Path+FLAG_NAME+'bvals', Data_Path+FLAG_NAME+'bvecs')
ae = amico.Evaluation(Data_Path+FLAG_NAME)
ae.load_data('dwi_data.nii.gz', 'bvals.scheme', mask_filename='mask_S93.nii.gz', b0_thr=5 )
ae.set_model('NODDI')
ae.generate_kernels()
ae.load_kernels()
ae.fit()
ae.save_results()
################################################################################


