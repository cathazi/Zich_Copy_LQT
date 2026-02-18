function util_ui_view_menu

f = filesep;

% Get path to toolkit
[lqt_path, ~,~] = fileparts(which('lqt_start_ui.m'));
addpath(genpath(lqt_path));
addpath(genpath([lqt_path(1:end-9) 'Support_Tools']));

% Get dsi_studio folder
clc
disp('Please select the patient cfg.mat file');
[cfg_file, cfg_path] = uigetfile(pwd, 'Please select patient cfg.mat file (created during processing)');
load([cfg_path f cfg_file]);

% set other options
% Set output options
prompt = {'Percentile Threshold for Displaying SSPL Increases (1-100)',...
    'Parcel Damage Threshold for Displaying SSPL Increases (1-100)',...
    'Tract Disconnection Threshold for Displaying Tract Disconnections (1-100)'};
name = 'Input additional information';
numlines = 1;
default_answer = {'75', '100',  '5'};
my_answers = inputdlg(prompt, name, numlines, default_answer);

% Percentile threshold for displaying SSPL increases. Will only display SSPL increases above percentile threshold (Default = 90).
cfg.delta_sspl_thresh = str2num(my_answers{1}); 
% Parcel damage threshold for displaying SSPL increases. Will not display SSPL increases for parcels with % damage greater than or equal to the threshold (default = 100)
cfg.parcel_dmg_thresh = str2num(my_answers{2});
% Tract disconnection threshold for displaying tracts in summary figure. Will not display data for tracts with % disconnection below threshold (Default = 5)
cfg.tract_sdc_thresh = str2num(my_answers{3});

disp(['Creating summary figures for ' cfg.pat_id '...']);

% create summary plots
util_plot_summaries(cfg);

end