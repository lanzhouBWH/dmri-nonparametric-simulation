### Import Packages ############################################################
import amico
import os
import array as arr
import numpy as np
import string
import shutil
################################################################################


### Import Packages ############################################################
Index=int(os.getenv('LSB_JOBINDEX'))
print(Index)
Subject_ID=['A', 'B', 'C', 'D', 'E', 'F', 'G', 'I', 'J', 'K'];
scanner_list = ['Connectom','Prisma'];
stage_list = ['sa','st'];
Year='2018';
Comb=np.array(np.meshgrid([0, 1], range(0,10) ,[1])).T.reshape(-1,3)
SubIndex=Comb[Index-1,1];
scanner_ind=Comb[Index-1,0];
Root_Data_Path='/data/cci_radiology/Project_Data/' + Year +'_data_with_t1_preprocessed/' +Subject_ID[SubIndex]+'/'
os.chdir(Root_Data_Path)
################################################################################

dir_path=Root_Data_Path+scanner_list[scanner_ind]+'/kernels'
try:
    shutil.rmtree(dir_path)
except OSError as e:
    print("Error: %s : %s" % (dir_path, e.strerror))

### Run the 'st' Codes ##############################################################
amico.util.fsl2scheme(scanner_list[scanner_ind]+'/st/Adjusted4bvals.txt', scanner_list[scanner_ind]+'/st/Adjusted4bvecs.txt')
ae = amico.Evaluation(scanner_list[scanner_ind], 'st')
ae.load_data( 'Adjusted4dwi_data.nii.gz', 'Adjusted4bvals.scheme', mask_filename='t1_mask_warped.nii.gz', b0_thr=0 )
ae.set_model("NODDI")
ae.generate_kernels()
ae.load_kernels()
ae.fit()
ae.save_results('Adjusted')
################################################################################

dir_path=Root_Data_Path+scanner_list[scanner_ind]+'/kernels'
try:
    shutil.rmtree(dir_path)
except OSError as e:
    print("Error: %s : %s" % (dir_path, e.strerror))

### Run the 'sa' Codes ##############################################################
amico.util.fsl2scheme(scanner_list[scanner_ind]+'/sa/Adjusted4bvals.txt', scanner_list[scanner_ind]+'/sa/Adjusted4bvecs.txt')
ae = amico.Evaluation(scanner_list[scanner_ind], 'sa')
ae.load_data( 'Adjusted4dwi_data.nii.gz', 'Adjusted4bvals.scheme', mask_filename='t1_mask_warped.nii.gz', b0_thr=0 )
ae.set_model("NODDI")
ae.generate_kernels()
ae.load_kernels()
ae.fit()
ae.save_results('Adjusted')
################################################################################

dir_path=Root_Data_Path+scanner_list[scanner_ind]+'/kernels'
try:
    shutil.rmtree(dir_path)
except OSError as e:
    print("Error: %s : %s" % (dir_path, e.strerror))
