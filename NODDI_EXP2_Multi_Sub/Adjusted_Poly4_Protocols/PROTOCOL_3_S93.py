### Import Packages ############################################################
import amico
import os
import array as arr
import numpy as np
import string
import shutil
################################################################################

import itertools
def expandgrid(*itrs):
   product = list(itertools.product(*itrs))
   return {'Var{}'.format(i+1):[x[i] for x in product] for i in range(len(itrs))}

Subject_List=[100206, 100307, 100408, 100610, 101006];
REP_List=list(range(1, 51));
comb=expandgrid(Subject_List, REP_List)
PROTOCOL=3
Poly=4
Region='mask_S93'

Index=int(os.getenv('SLURM_ARRAY_TASK_ID'))-1
REP=comb['Var2'][Index];
Subject=comb['Var1'][Index];

Data_Path='/data/cci_radiology/Diffusion_Weighted_Project/Saving_Path/Poly'+str(Poly)+'_Data/'+str(Subject)+'/';
FLAG_NAME='Protocol_'+str(PROTOCOL)+'/'+Region+'_Rep_'+str(REP)+"/";

### Run the 'st' Codes ##############################################################
amico.util.fsl2scheme(Data_Path+FLAG_NAME+'bvals.txt', Data_Path+FLAG_NAME+'bvecs.txt')
ae = amico.Evaluation(Data_Path+FLAG_NAME)
ae.load_data('dwi_data.nii.gz', 'bvals.scheme', mask_filename='mask_S93.nii.gz', b0_thr=0 )
ae.set_model('NODDI')
ae.generate_kernels()
ae.load_kernels()
ae.fit()
ae.save_results()
################################################################################

import os
import shutil

def remove_except_amico(directory):
    for item in os.listdir(directory):
        item_path = os.path.join(directory, item)
        if item == "AMICO":
            continue
        if os.path.isfile(item_path) or os.path.islink(item_path):
            os.unlink(item_path)
        elif os.path.isdir(item_path):
            shutil.rmtree(item_path)

# Specify the directory you want to clean
directory = Data_Path+FLAG_NAME
remove_except_amico(directory)
