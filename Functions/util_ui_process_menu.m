function cfg = util_ui_process_menu

f = filesep;

% Get path to toolkit
[lqt_path, ~,~] = fileparts(which('lqt_start_ui.m'));
addpath(genpath(lqt_path));
addpath(genpath([lqt_path(1:end-9) 'Support_Tools']));

% Get dsi_studio folder
clc
disp('Loading dsi_studio path file...');
cd(lqt_path(1:end-9));
try 
    load('dsi_path');
    cfg.dsi_path = dsi_path;
catch
    [filename, filepath]  = uigetfile(pwd, 'Please select dsi_studio executable file');
    if filepath == 0
        error('Error: No file selected. Please try again');
    end
    dsi_path = [filepath, filename];
    cfg.dsi_path = dsi_path;
    save dsi_path dsi_path;
end
clc

% Get paths to .fib and .trk files
cfg.source_path = [lqt_path(1:end-9) 'Support_Tools' f 'Tractography_Atlas'];

% Select lesion filepaths
disp('Please select the MNI-registered lesion file (.nii or .nii.gz');
[l_filename, filepath] = uigetfile({'*.nii;*.nii.gz', '.nii, .nii.gz (Nifti Files)'; '*.*', 'All Files'}, 'Select MNI-registered lesion .nii file', 'MultiSelect', 'on');
if filepath == 0
    error('Error: No lesion files selected. Please try again.');
end
if iscell(l_filename) == 1
    for i = 1:length(l_filename)
        lesion_paths{i} = fullfile(filepath, l_filename{i});
    end
else
    lesion_paths{1} = fullfile(filepath, l_filename);
    temp = l_filename; clear l_filename
    l_filename{1} = temp; clear temp
end
clc

% Select parcellation filepath
p_choice1 = questdlg('Use a default parcellation? (Lesion file dimensions must be 182x218x182)', 'Select Parcellation', 'Yes', 'No', 'Yes');
if isempty(p_choice1) == 1
    error('Error: No parcellation selected. Please try again');
end
switch p_choice1
    case 'Yes'
        cd([lqt_path(1:end-9) 'Support_Tools' f 'Parcellations' f 'Schaefer_Yeo' f 'Plus_Subcort']);
        parcel_files = dir('*.nii');
        coord_files = dir('*.mat');
        [selection, ok] = listdlg('PromptString', 'Select a parcellation:', 'SelectionMode', 'Single', ...
            'ListSize', [400 500],'ListString', {parcel_files.name});
        if ok == 0
            error('Error: No parcellation files selected. Please try again.');
        else
            cfg.parcel_path = fullfile(pwd, parcel_files(selection).name);
        end
        is_1000 = strfind(parcel_files(selection).name, '1000');
        if isempty(is_1000) == 0
            n_parcs = '1000';
        else
            n_parcs = parcel_files(selection).name(14:16);
        end
        is_17 = strfind(parcel_files(selection).name, '17');
        if isempty(is_17) == 0
            n_nets = '17';
        else
            n_nets = '7';
        end      
        cfg.file_suffix = ['Yeo_' n_parcs '_' n_nets];       
        load(coord_files(selection).name);
        cfg.node_label = t.RegionName; %t.RegionName; % n_regions by 1 cell array of strings corresponding to node labels (i.e. parcel names)
        cfg.node_color = t.NetworkID; %t.NetworkID; % n_regions-by-1 array of integer values corresponding to e.g. network assignments or partitions (used to color nodes in external viewers)
        cfg.parcel_coords = [t.X, t.Y, t.Z]; % Parcel coordinates. Used for plotting ball and stick brain graph. If not supplied, they will be estimated from the parcel file
    case 'No'
        disp('Please select the MNI-registered parcellation file (.nii or .nii.gz');
        disp('Note: Parcellation file must have identical image dimensions as lesion file');
        [filename, filepath]  = uigetfile({'*.nii;*.nii.gz', '.nii, .nii.gz (Nifti Files)'; '*.*', 'All Files'}, 'Select MNI-registered parcellation .nii file (must match lesion dimensions)');
        if filename == 0
            error('Error: No parcellation file selected. Please try again.');
        else
            cfg.parcel_path = fullfile(filepath, filename);
            prompt = {'Enter parcellation suffix (to append to output files'};
            name = 'Parcellation suffix';
            numlines = 1;
            default_answer = {'_custom_parc'};
            my_answers = inputdlg(prompt, name, numlines, default_answer);
            if isempty(my_answers{1})
                print('No suffix selected. Files will be suffixed with "custom_parc"');
                my_answers{1} = default_answer{1};
            end
            cfg.file_suffix = my_answers{1};
        end
end
cd(lqt_path(1:end-9));
clc

% Select output directory
disp('Please select the folder where you would like to save the outputs (New folders will be made for each patient within this folder)');
cfg.out_path = uigetdir(pwd, 'Please select the folder where outputs should be saved');
clc
if cfg.out_path == 0
    error('Error: No directory selected. Please try again.');
end

% Set output options
c_choice = questdlg('Which connection criterion do you want to use?', 'Connection Criterion', 'End', 'Pass', 'End');
if isempty(c_choice) == 1
    error('Error: connection criterion not selected. Please try again');
end
switch c_choice
    case 'End'
        cfg.con_type = 'end';
    case 'Pass'
        cfg.con_type = 'pass';
end
prompt = {'Spared Connection Threshold for SSPLs (integer between 1 and 100)', 'Smoothing Kernel FWHM for Voxel Maps (real number)'};
name = 'Enter additional parameters.';
numlines = 1;
default_answer = {'50', '2'};
my_answers = inputdlg(prompt, name, numlines, default_answer);
if isempty(my_answers{1})
    disp('No threshold selected. Default threshold (50) will be used.');
    cfg.sspl_spared_thresh = 50;
elseif str2num(my_answers{1}) > 100 || str2num(my_answers{1}) < 1
    error('Error: SSPL threshold out of bounds. Please try again.');
else
    cfg.sspl_spared_thresh = str2num(my_answers{1});
end
if isempty(my_answers{2})
    disp('No smoothing kernel selected. Default kernel (2) will be used.');
elseif str2num(my_answers{2}) < 0
    error('Error: Negative value entered for smoothing kernel. Please try again.');
else
    cfg.smooth = str2num(my_answers{2});
end

% Loop over lesion files and create measures
for i = 1:length(lesion_paths)
    % Get patient lesion file and patient ID
    cfg.lesion_path = lesion_paths{i}; % set lesion path to the current lesion
    if ~isempty(strfind(l_filename{i}, '.gz'))
        cfg.pat_id = l_filename{i}(1:end-7);
    else
        cfg.pat_id = l_filename{i}(1:end-4);
    end
    cd(cfg.out_path);
    if isfolder(cfg.pat_id)==0
        mkdir(cfg.pat_id);
    end
    cd(['.' f cfg.pat_id]);
    save cfg cfg
    % Create Damage and Disconnection Measures 
    % Get parcel damage for patient
    util_get_parcel_damage(cfg);
    % Get parcel SDC and SSPL measures for patient
    util_get_parcel_cons(cfg);
    % Get tract SDC for patient
    util_get_tract_discon(cfg);
    % save cfg file for this patient
    cd(fullfile(cfg.out_path, cfg.pat_id));
    save cfg cfg
end

end