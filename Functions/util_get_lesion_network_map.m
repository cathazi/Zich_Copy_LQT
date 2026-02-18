%% util_get_lesion_network_map
% This function takes an MNI-registered lesion (must be 111 voxel size with 182x218x182 image dimensions),
% and uses the Brainnetome atlas to obtain lesion-network maps, computed as a weighted (by damage) average of 
% the FC maps for lesioned parcels. 

% Inputs: cfg structure
% Outputs: lesion network map nifti file

function util_get_lesion_network_map(cfg)

f = filesep;

% make output directory if necessary
cd(cfg.out_path);
if isdir(cfg.pat_id)==0
    mkdir(cfg.pat_id);
end
cd(['.' f cfg.pat_id]);

% get relevant paths
cd(fullfile(cfg.out_path, cfg.pat_id));
mkdir('Lesion_Network_Map');
cfg.lesion_network_path = fullfile(cfg.out_path, cfg.pat_id, 'Lesion_Network_Map');

% load lesion and BN atlas
lesion = load_nii(cfg.lesion_path);
bn_atlas = load_nii(fullfile(cfg.source_path(1:end-19), 'Parcellations', 'BN_Atlas_246_1mm.nii.gz'));
bn_atlas.img = single(bn_atlas.img);
lesion.img = single(lesion.img);
lesion.img(lesion.img > 0) = 1;
fc_dir = fullfile(cfg.source_path(1:end-19), 'BNA_FC_3D_246');

% Identify regions affected by lesion
lesion_atlas = lesion.img.*bn_atlas.img;
l_parcs = unique(lesion_atlas(lesion_atlas>0));

% If lesion affected at least 1 parcel:
if ~isempty(l_parcs)
    
    % go to directory with FC maps and pre-allocate fc matrix
    cd(fc_dir);
    fc_maps = zeros([numel(l_parcs) size(lesion_atlas)]);
    
    % loop over parcels
    for i = 1:length(l_parcs)
        if l_parcs(i) < 10
            prefix = ['00'];
        elseif l_parcs(i) >= 10 & l_parcs(i) < 100
            prefix = ['0'];
        else
            prefix = [''];
        end
        % compute parcel overlap 
        p_olap(i) = numel(lesion_atlas(lesion_atlas==l_parcs(i)))./numel(bn_atlas.img(bn_atlas.img==l_parcs(i)));
        % load parcels 
        fc = load_nii([prefix num2str(l_parcs(i)) '_111.nii']);
        % weight FC map by amount of damage 
        fc_maps(i,:,:,:) = fc.img.*p_olap(i);
    end
    
    % go to output directory
    cd(cfg.lesion_network_path);
    % save maps as weighted average of FC maps
    temp = fc;
    temp.img = squeeze(nansum(fc_maps))./nansum(p_olap);
    save_nii(temp, [cfg.pat_id '_brainnetome_lesion_network_map.nii']);
end
end