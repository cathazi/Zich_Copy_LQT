%% util_get_parcel_damage
% This function uses an MNI-registered lesion file and an MNI-registered brain parcellation to estimate
% the amount of damage sustained by each brain region.

% Inputs
% This function takes a cfg structure as input (see manual or example scripts for details on cfg structure contents)

% Outputs
% This function outputs the following files:
% 1. a file with the suffix _percent_damage.nii. Contains a map where voxel values correspond to the % of the associated parcel that was damaged by the lesion.
% 2. a file with the suffix _percent_damage.mat. Contains an array with % damage values for each parcel in the brain parcellation.

% Joseph Griffis, 2020

function [pcd_vect, pcd_vol] = util_get_parcel_damage(cfg)

f = filesep;

lesion = load_nii(cfg.lesion_path);
parcels = load_nii(cfg.parcel_path);

% ensure lesion is single type
lesion.img = single(lesion.img);

% Check if lesion and parcels are the same dimensions
if size(lesion.img) ~= size(parcels.img)
    error('Lesion and parcel volumes have different dimensions. Please make sure that both volumes are in the same space and have identical dimensions.');
else
    disp('Lesion and parcel volumes have identical dimensions; computing parcel damage measures.');
end

% Get parcel damage measures

pcd_vol = parcels; pcd_vol.img(:)=0; % will hold lesioned parcel values
pcd_vect = zeros(1, numel(unique(parcels.img(parcels.img>0)))); % preallocate pcd_vect
idx = unique(parcels.img(parcels.img > 0));
for i = 1:numel(idx) % loop through parcels
    disp(['Progress: ' num2str(i) '/' num2str(numel(unique(parcels.img(parcels.img>0)))) ' parcels evaluated']);
    temp2 = parcels.img; % create temp file
    temp2(temp2 ~= idx(i)) = 0; % set all voxels not corresponding to this parcel to 0
    temp2(temp2 == idx(i)) = 1; % set all voxels corresponding to this parcel to 1
    temp2 = logical(temp2);
    pcd_vect(1,i) = (numel(find(lesion.img.*temp2))./numel(find(temp2)))*100; % get percent of parcel damaged
    pcd_vol.img(parcels.img==i) = pcd_vect(1,i); % put into volume
end
disp('Finished computing parcel damage measures');

% save parcel damage measures
cd(cfg.out_path);
if isfolder(cfg.pat_id)==0
    mkdir(cfg.pat_id);
end
cd(['.' f cfg.pat_id]);
save_nii(lesion, [cfg.pat_id '_lesion.nii']);
if isfolder('Parcel_Damage') == 0
    mkdir('Parcel_Damage');
end
cd(['.' f 'Parcel_Damage']);
save_nii(pcd_vol, [cfg.pat_id '_' cfg.file_suffix '_percent_damage.nii']);
save([cfg.pat_id '_' cfg.file_suffix '_percent_damage.mat'], 'pcd_vect');

end
