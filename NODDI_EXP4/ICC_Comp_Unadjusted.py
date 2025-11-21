import nibabel as nib
import numpy as np
from dipy.segment.mask import applymask
import pandas as pd
import os
import glob
import csv


def icc(visit_1_arr, visit_2_arr):
    #Define ICC function - taken from https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0219854#sec036
    k = 2 #Number of timepoints (raters)
    n = visit_1_arr.shape[3] #Number of subjects
    x_hat = 1/(k*n) * np.sum(visit_1_arr + visit_2_arr, axis = -1) #Grand total mean across measurements and subjects
    S = 1/k * (visit_1_arr + visit_2_arr) #Mean for each subject
    M_1 = 1/n * np.sum(visit_1_arr, axis = -1) #Mean for first timepoint
    M_2 = 1/n * np.sum(visit_2_arr, axis = -1) #Mean for second timepoint
    M = np.append(M_1[...,None], M_2[...,None], axis = -1) #Stack timepoint averages for calculation
    SSBS = k*np.sum((S - x_hat[...,None])**2, axis = -1) #Sum of squares between subjects, multiply times k for k timepoints
    SSBM = n * np.sum((M - x_hat[...,None])**2, axis = -1) #Sum of squares between measurements
    SST = np.sum((visit_1_arr - x_hat[...,None])**2, axis = -1) + np.sum((visit_2_arr - x_hat[...,None])**2, axis = -1) #Total sum of squares
    SSE = SST - SSBS - SSBM #Sum of square of the errors (residuals)
    SSWS = SST - SSBS #Sum of squares within subjects
    MSBS = SSBS/(n - 1)
    MSE = SSE/((n-1)*(k-1))
    MSBM = SSBM/(k-1)
    MSWS = SSWS/(n*(k-1))
    #ICC = (MSBS-MSE)/(MSBS+(k-1)*MSE+(k/n)*(MSBM-MSE))
    ICC = (MSBS-MSWS)/(MSBS + (k-1)*MSWS)
    return ICC

def icc_four(visit_1_arr, visit_2_arr,visit_3_arr, visit_4_arr):
    #Define ICC function - taken from https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0219854#sec036
    k = 4 #Number of timepoints (raters)
    n = visit_1_arr.shape[3] #Number of subjects
    x_hat = 1/(k*n) * np.sum(visit_1_arr + visit_2_arr+visit_3_arr+ visit_4_arr, axis = -1) #Grand total mean across measurements and subjects
    S = 1/k * (visit_1_arr + visit_2_arr+visit_3_arr+ visit_4_arr) #Mean for each subject
    
    M_1 = 1/n * np.sum(visit_1_arr, axis = -1) #Mean for first timepoint
    M_2 = 1/n * np.sum(visit_2_arr, axis = -1) #Mean for second timepoint
    M_3 = 1/n * np.sum(visit_3_arr, axis = -1) #Mean for second timepoint
    M_4 = 1/n * np.sum(visit_4_arr, axis = -1) #Mean for second timepoint
    
    arrays = []
    arrays.append(M_1);arrays.append(M_2);arrays.append(M_3);arrays.append(M_4)
    M = np.stack(arrays, axis=-1)
    
    
    SSBS = k*np.sum((S - x_hat[...,None])**2, axis = -1) #Sum of squares between subjects, multiply times k for k timepoints
    SSBM = n * np.sum((M - x_hat[...,None])**2, axis = -1) #Sum of squares between measurements
    SST = np.sum((visit_1_arr - x_hat[...,None])**2, axis = -1) + np.sum((visit_2_arr - x_hat[...,None])**2, axis = -1)+np.sum((visit_3_arr - x_hat[...,None])**2, axis = -1)+np.sum((visit_4_arr - x_hat[...,None])**2, axis = -1) #Total sum of squares
    SSE = SST - SSBS - SSBM #Sum of square of the errors (residuals)
    SSWS = SST - SSBS #Sum of squares within subjects
    MSBS = SSBS/(n - 1)
    MSE = SSE/((n-1)*(k-1))
    MSBM = SSBM/(k-1)
    MSWS = SSWS/(n*(k-1))
    #ICC = (MSBS-MSE)/(MSBS+(k-1)*MSE+(k/n)*(MSBM-MSE))
    ICC = (MSBS-MSWS)/(MSBS + (k-1)*MSWS)
    return ICC






###### Defining Important Paths ################################################
fitting="Unadjusted"
Year=2018
scanner_list=["Connectom","Prisma"]
stage_list=["sa","st"]
Subject_ID=["A","B","C","D","E","F","G","I","J","K"]
Root_Data_Path="/data/cci_radiology/Project_Data/"+str(Year)+"_data_with_t1_preprocessed/"
################################################################################



Connectom_sa=[]
for i in (range(0, 10, 1)):
  temp = nib.load(Root_Data_Path+Subject_ID[i]+"/"+"Connectom"+"/"+"sa"+"/"+"AMICO/NODDI_"+fitting+"/Combat_FIT_OD_MNI.nii.gz").get_fdata()
  Connectom_sa.append(temp)

Connectom_sa = np.stack(Connectom_sa, axis=-1)

Connectom_st=[]
for i in (range(0, 10, 1)):
  temp = nib.load(Root_Data_Path+Subject_ID[i]+"/"+"Connectom"+"/"+"st"+"/"+"AMICO/NODDI_"+fitting+"/Combat_FIT_OD_MNI.nii.gz").get_fdata()
  Connectom_st.append(temp)

Connectom_st = np.stack(Connectom_st, axis=-1)

Prisma_sa=[]
for i in (range(0, 10, 1)):
  temp = nib.load(Root_Data_Path+Subject_ID[i]+"/"+"Prisma"+"/"+"sa"+"/"+"AMICO/NODDI_"+fitting+"/Combat_FIT_OD_MNI.nii.gz").get_fdata()
  Prisma_sa.append(temp)

Prisma_sa = np.stack(Prisma_sa, axis=-1)

Prisma_st=[]
for i in (range(0, 10, 1)):
  temp = nib.load(Root_Data_Path+Subject_ID[i]+"/"+"Prisma"+"/"+"st"+"/"+"AMICO/NODDI_"+fitting+"/Combat_FIT_OD_MNI.nii.gz").get_fdata()
  Prisma_st.append(temp)

Prisma_st = np.stack(Prisma_st, axis=-1)


visit_1_arr=Connectom_sa;visit_2_arr=Connectom_st;visit_3_arr=Prisma_sa;visit_4_arr=Prisma_st


ICC=icc_four(Connectom_sa, Connectom_st,Prisma_sa,Prisma_st)
img= nib.Nifti1Image(ICC, np.eye(4))
nib.save(img, "/data/cci_radiology/Diffusion_Weighted_Project/NODDI_EXP4/Sum_Obj/"+fitting+"_ICC.nii.gz")




