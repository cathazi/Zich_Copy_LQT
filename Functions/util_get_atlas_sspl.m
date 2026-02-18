%% util_get_atlas_sspl.m
% This function computes the structural shortest path length (SSPL) between brain regions
% for an SC atlas. See Griffis et al. (2019, NeuroImage) for more details.

% This function uses the atlas SC matrix to compute an atlas SSPL matrix 
% containing SSPLs between each pair of brain regions. It assumes that you have already 
% run util_get_parcel_atlas to obtain the 
% atlas SC matrix.

% This function uses the BCT function breadthdist to compute SSPLs based on the binary atlas SC matrix.

% This function outputs:
% 1. a file with the suffix _sspl_matrix.mat -- this contains the raw SSPL matrix computed from the binarized atlas SC matrix.
% Note that the atlas SC matrix is binarized so that all non-zero connections are included.


function util_get_atlas_sspl(cfg)

f = filesep;

% Check to make sure that atlas folder has been created 
cd(cfg.out_path);
if isfolder('Atlas') == 0
    error('Atlas folder does not exist in output directory; cannot compute atlas SSPLs until atlas SC matrix has been created. Please create atlas SC matrix and retry.');
end

% if it exists, navigate to atlas folder
cd(['.' f 'Atlas']);

% find and load SC matrix file
atlas_file = dir('*connectivity.mat');
atlas = load(atlas_file(1).name, 'connectivity');

% get SSPLs for atlas
[~, sspl_matrix] = breadthdist(double(atlas.connectivity>0)); % SSPL for end atlas
sspl_matrix(find(eye(size(sspl_matrix))))=NaN; % set diagonal to NaN
sspl_matrix(isinf(sspl_matrix)) = NaN; % set any Inf values to NaN
out_file = fullfile(pwd, ['atlas_' cfg.file_suffix '_SSPL_matrix.mat']);
save(out_file, 'sspl_matrix');

end