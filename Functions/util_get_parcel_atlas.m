%% util_get_parcel_atlas
% This function computes parcel-based direct structural connectivity measures using an MNI-registered brain parcellation and the curated HCP-842 structural connectome template described in Yeh et al., (2018 - NeuroImage)
% It also outputs voxel-wise tract density imaging (TDI) maps as nifti files. 

%%%% Inputs
% This function takes a cfg structure as input (see manual or example scripts for details on cfg structure contents)

%%%% Outputs
% This function outputs the following files:
% 1. a .trk.gz file. This contains all of the streamlines in the atlas and is redundant with the file all_tracts_1mm.nii.gz. Can be deleted if desired
% 2. a .mat file with the suffix .connectivity.mat. This contains both the structural connection matrix (connectivity) and parcel names (name), although you must use char(name) to convert to actual names. 
% 3. a .txt file with the suffix .network_measures.txt. This file contains various graph measures for the SC matrix
% 4. a .txt file with the suffix .connectogram.txt. This file contains a connectogram that can be viewed on http://mkweb.bcgsc.ca/tableviewer/visualize/ by checking the two size options in step 2A (col with row size, row with col size)
% 5. a .tdi.nii.gz file named the same way as the .trk.gz file. This contains a nifti image volume with track density imaging (TDI) values from the .trk.gz file at each voxel. It is essentially a way of converting the .trk.gz file into voxel space. Higher values indicate higher streamline densities at each grid element (voxel).

% Joseph Griffis 2020
function util_get_parcel_atlas(cfg)

f = filesep;

% file name for output tracts
cd(cfg.out_path);
if isfolder('Atlas') == 0
    mkdir('Atlas');
end
cd(['.' f 'Atlas']);
out_file = fullfile(pwd, ['atlas_' cfg.file_suffix '.trk.gz']);

eval(['! ' cfg.dsi_path ' --action=ana --source=' [cfg.source_path f 'HCP842_1mm.fib.gz'] ' --tract=' [cfg.source_path f 'all_tracts_1mm.trk.gz'] ...
    ' --output=' out_file ' --connectivity=' cfg.parcel_path ' --connectivity_type=' cfg.con_type...
    ' --connectivity_threshold=0 --export=tdi']);

disp('Finished creating atlas files');
    
end