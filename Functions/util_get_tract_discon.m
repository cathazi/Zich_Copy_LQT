%% util_get_tract_discon 
% This function computes tract-based disconnection measures using an MNI-registered lesion and the tract segmentations obtained from the
% curated HCP-842 tractography atlas as described in Yeh et al., (2018 - NeuroImage). Note that the corpus callosum was split into segments using the 
% FreeSurfer callosal segment ROIs as in Griffis et al., (2019 - Cell Reports).

%%%% Inputs
% This function takes a cfg structure as input (see manual or example scripts for details on cfg structure contents)

%%%% Outputs
% This function outputs the following files:
% 1. a file with the suffix _percent_discon_tracts.mat. This file contains, for each tract in the atas, the percent of streamlines that were disconnected by the lesion (i.e. tract_discon). It also contains a cell array of corresponding tract labels (i.e. tract_name).

% This function requires that the atlas structural connectome already have been computed.
% Joseph Griffis 2020

function util_get_tract_discon(cfg)

f = filesep;

% navigate to All_Tracts folder
cd(fullfile(cfg.source_path, 'All_Tracts'));
my_tracts = dir('*.trk.gz');

% Path to output tracts
cd(cfg.out_path);
if isfolder(cfg.pat_id) == 0
    mkdir(cfg.pat_id);
end
cd(['.' f cfg.pat_id]);
if isfolder('Tract_Disconnection') == 0
    mkdir('Tract_Disconnection');
end
cd(['.' f 'Tract_Disconnection']);

% loop over tracts 
for i = 1:length(my_tracts)
   
    % output file name
    out_file = fullfile(pwd, [my_tracts(i).name(1:end-7) '.trk.gz']);
    
    % compute tract disconnection
    eval(['! ' cfg.dsi_path ' --action=ana --source=' [cfg.source_path f 'HCP842_1mm.fib.gz'] ' --tract=' [cfg.source_path f 'All_Tracts' f my_tracts(i).name] ' --roi=' cfg.lesion_path...
        ' --output=' out_file ' --export=stat']);
    clc;
    
    % Create empty text file if it does not exist (necessary because some versions of DSI_Studio don't output anything for null results)
    if ~exist([my_tracts(i).name(1:end-7) '.trk.gz.stat.txt'])
        fileID = fopen([my_tracts(i).name(1:end-7) '.trk.gz.stat.txt'], 'w');
        fprintf(fileID, '%s %s %s %f32 %s %s', []);
        fclose(fileID);
    end
    
end

% delete output tract files
delete('*.trk.gz');

% get tract stats for each tract
my_stats = dir('*.txt');
tract_name = cell(length(my_stats),1);
tract_discon = zeros(length(my_stats),1);
for k = 1:length(my_stats)
    
    % open file and get tract name
    fid = fopen(my_stats(k).name);
    tract_name{k} = my_stats(k).name(1:length(my_stats(k).name)-16);
    
    % get number of streamlines in each tract that pass through the
    % lesion
    C = textscan(fid, '%s %s %s %f32 %s %s');
    if isempty(C{4})==0
        tract_discon(k) = C{4}(1); % relevant field
    else
        tract_discon(k) = 0; % if it's empty, tract was not disconnected at all
    end
    
    % close file
    fclose(fid);
end
% % delete text files
delete('*.txt');

% load atlas streamline counts
load(fullfile(cfg.source_path, 'All_Tracts', 'tract_counts.mat'));

% convert streamline counts to % disconnection
tract_discon = 100.*(tract_discon./tract_counts');

% save tracts and navigate back to output directory
save([cfg.pat_id '_percent_discon_tracts.mat'], 'tract_discon', 'tract_name');

disp('Finished computing patient disconnection measures.');

end
