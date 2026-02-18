%% util_get_patient_sspl.m
% This function computes increases in the structural shortest path length (SSPL) between brain regions
% associated with focal lesions. See Griffis et al. (2019, NeuroImage) for more details.

% This function uses the parcel spared SC matrix and atlas SSPL matrix to compute a delta SSPL matrix 
% containing increases in SSPLs between each pair of brain regions. It assumes that you have already 
% run util_get_parcel_atlas, util_get_parcel_discon, and util_get_atlas_sspl modules to obtain the 
% atlas SC matrix, patient SDC and SC matrices, and atlas SSPL matrix, respectively. 

% This function uses the BCT function breadthdist to compute SSPLs based on the binary spared SC matrix
% obtained for the patient. The spared SC matrix is binarized based on the value provided in cfg.sspl_spared_thresh, which
% corresponds to the minimum % spared value required for a connection to be considered viable. 
% For example, if cfg.sspl_spared_thresh == 100, then only connections that were completely un-affected by the lesion will be considered
% in the computation of the SSPL matrix, while if cfg.sspl_spared_thresh == 10, then all connections with up to 90% disconnection will be considered 
% in the computation of the SSPL matrix.

% This function outputs:
% 1. a file with the suffix _SSPL_matrix.mat -- this contains the raw SSPL matrix computed from the binarized spared SC matrix using the breadth-first search algorithm.
% 2. a file with the suffix _delta_SSPL_matrix.mat -- this contains the increases in SSPLs relative to the atlas SSPL matrix caused by the lesion (including both direct and indirect disconnections; see Griffis et al., 2020 -- NeuroImage)
% 3. a file with the suffix _delta_SSPL.node -- this contains the node information for loading the delta SSPL matrix into an external viewer. Node sizes are proportional to the total SSPL increases for each node (relative to the max increase). Node colors can be set using cfg.node_color, but if not, are analogous to node sizes.
% 4. a file with the suffix _delta_SSPL.edge -- this contains the edge information for loading the delta SSPL matrix into an external viewer.
% 5. a file with the suffix _indirect_SDC_matrix.mat -- this contains the delta_SSPL matrix, masked to remove direct disconnections by setting them to 0, thus retaining only SSPL increases for region pairs that did not suffer direct disconnections (see Griffis et al,. 2020 -- NeuroImage).
% 6. a file with the suffix _indirect_SDC.node -- same as (3), but for the indirect SDC matrix
% 7. a file with the suffix _indirect_SDC.edge -- same as (4), but for the indirect SDC matrix

% Note that if the lesion leads to the SSPL between a region pair to be undefined (i.e. = Inf), then this value is replaced
% by a value equal to 1 plus the maximum non-Inf value in the atlas SSPL matrix.

function util_get_patient_sspl(cfg)

f = filesep;

% file name for output tracts
cd(cfg.out_path);
if isfolder('Atlas') == 0
    error('Atlas folder does not exist in output directory; cannot compute changes in SSPLs until atlas SSPL matrix has been created. Please create atlas SSPL matrix and retry.');
end
% load atlas SSPL matrix
cd(['.' f 'Atlas']);
atlas_sspl = load(['atlas_' cfg.file_suffix '_SSPL_matrix.mat'], 'sspl_matrix');
% Load patient SC and SDC matrices
cd([cfg.out_path f cfg.pat_id]);
if isfolder('Parcel_Disconnection') == 0
    error('Atlas folder does not exist in output directory; cannot compute changes in SSPLs until atlas SSPL matrix has been created. Please create atlas SSPL matrix and retry.');
end
cd(['.' f 'Parcel_Disconnection']);
load([cfg.pat_id '_' cfg.file_suffix '_percent_parcel_spared_SC.mat'], 'pct_spared_sc_matrix');
load([cfg.pat_id '_' cfg.file_suffix '_percent_parcel_SDC.mat'], 'pct_sdc_matrix');

cd('..');
if isfolder('Parcel_SSPL') == 0
    mkdir('Parcel_SSPL');
end
cd(['.' f 'Parcel_SSPL']);

% get SSPLs for patient
if cfg.sspl_spared_thresh > 100 || cfg.sspl_spared_thresh < 1
    error('Error: SSPL threshold out of bounds. Please check and try again');
end
[~, sspl_matrix] = breadthdist(double(pct_spared_sc_matrix>=cfg.sspl_spared_thresh)); % compute SSPLs for threshold
sspl_matrix(find(eye(size(sspl_matrix))))=NaN; % set diagonal to NaN
sspl_matrix(isnan(atlas_sspl.sspl_matrix)) = NaN;
save([cfg.pat_id '_' cfg.file_suffix '_SSPL_matrix.mat'], 'sspl_matrix');

% get delta SSPLs for patient
sspl_matrix(isinf(sspl_matrix)) = max(atlas_sspl.sspl_matrix(:))+1;
delta_sspl_matrix = sspl_matrix-atlas_sspl.sspl_matrix;
delta_sspl_matrix(isnan(delta_sspl_matrix))=0;
save([cfg.pat_id '_' cfg.file_suffix '_delta_SSPL_matrix.mat'], 'delta_sspl_matrix');

%%% output .node and .edge files for external viewers (e.g. MRIcroGL)

%Write out .edge files
dlmwrite([cfg.pat_id '_' cfg.file_suffix '_delta_SSPL.edge'], delta_sspl_matrix, 'delimiter', '\t', 'precision', 4);

% Write out .node files
if isempty(cfg.parcel_coords) == 1
    disp('Warning: Parcel coordinates not provided, attempting to estimate coordinates from parcellation image');
    cfg.parcel_coords = util_get_coords(cfg);
end
NodePos = cfg.parcel_coords; % ROI coords 
NodeSize = (sum(sspl_matrix,2)./(sum((atlas_sspl.sspl_matrix),2))); % size nodes according to % maximum # of affected connections in matrix
if ~isfield(cfg, 'node_color')
    NodeColor = NodeSize; % size nodes according to % maximum # of affected connections in matrix
elseif isfield(cfg, 'node_color') && isempty(cfg.node_color)
    NodeColor = NodeSize; % size nodes according to % maximum # of affected connections in matrix
else
    NodeColor = cfg.node_color;
end
if ~isfield(cfg, 'node_label') % set ROI labels
    NodeLabel = cellstr(num2str((1:1:size(delta_sspl_matrix,1))'));
elseif isfield(cfg, 'node_label') && isempty(cfg.node_label)
    NodeLabel = cellstr(num2str((1:1:size(delta_sspl_matrix,1))'));
else
    NodeLabel = cfg.node_label;
end
% construct output filename and save
OutputFile = fullfile(pwd, [cfg.pat_id '_' cfg.file_suffix '_delta_SSPL.node']); % output file name
C = gretna_gen_node_file(NodePos, NodeColor, NodeSize, NodeLabel, OutputFile);

disp('Finished creating patient SSPL and delta-SSPL matrices');

%%% output direct and indirect structural disconnection matrices
idc_matrix_mask = (delta_sspl_matrix > 0) - (pct_sdc_matrix > 0);
idc_matrix = delta_sspl_matrix;
idc_matrix(idc_matrix_mask==0)=0;
idc_matrix(isnan(idc_matrix))=0;
save([cfg.pat_id '_' cfg.file_suffix '_indirect_SDC.mat'], 'idc_matrix');

dlmwrite([cfg.pat_id '_' cfg.file_suffix '_indirect_SDC.edge'], idc_matrix, 'delimiter', '\t', 'precision', 4);
NodeSize = (sum(idc_matrix)./max(sum(idc_matrix,2))+.01)'; % size nodes according to % maximum # of affected connections in matrix
OutputFile = fullfile(pwd, [cfg.pat_id '_' cfg.file_suffix '_indirect_SDC.node']); % output file name
C = gretna_gen_node_file(NodePos, NodeColor, NodeSize, NodeLabel, OutputFile);

end