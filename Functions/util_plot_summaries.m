function util_plot_summaries(cfg)

close all
clear option

% If these fields are missing
if ~isfield(cfg, 'parcel_coords')
    cfg.parcel_coords = [];
end

% Plot parcel damage map

parcels = load_nii(cfg.parcel_path); % load parcels
if isfloat(parcels.img) == 0
    %parcels.img = float(parcels.img); %this is the original, but float
    %does not exist
    parcels.img = single(parcels.img);   
    parcels.hdr.dime.datatype = 16;
end
parcels.img(parcels.img > 0) = log(parcels.img(parcels.img>0));
parcel_dmg = load_nii(fullfile(cfg.out_path, cfg.pat_id, 'Parcel_Damage',...
    [cfg.pat_id '_' cfg.file_suffix '_percent_damage.nii'])); % load parcel damage
[x,y,z] = ind2sub(size(parcel_dmg.img), find(parcel_dmg.img==max(parcel_dmg.img(:))));
option.command = 'init';
option.setvalue.idx = find(parcel_dmg.img); % set idx value
option.setvalue.val = parcel_dmg.img(option.setvalue.idx); % set color value
option.setcolorindex = 9;
option.setviewpoint = mean([x,y,z],1);
% create plot
scrsz = get(groot,'ScreenSize');
h = figure('Position',[1 scrsz(4)/1 scrsz(3)/3.5 scrsz(4)/2.4]);
view_nii(h, parcels, option);
option.command = 'update';
view_nii(h, parcels, option);
h.MenuBar = 'figure';
set(gcf, 'color', 'w');

% Plot TDI map
clear option 
qa = load_nii(fullfile(cfg.source_path(1:end-19), 'HCP842_QA.nii'));
qa.img(qa.img > 0) = sqrt(qa.img(qa.img>0));
tdi = load_nii(fullfile(cfg.out_path, cfg.pat_id, 'Disconnection_Maps',...
    [cfg.pat_id '_' cfg.file_suffix '_percent_tdi.nii'])); % load parcel damage
[x,y,z] = ind2sub(size(tdi.img), find(tdi.img==max(tdi.img(:))));
option.command = 'init';
option.setvalue.idx = find(tdi.img); % set idx value
option.setvalue.val = tdi.img(option.setvalue.idx); % set color value
option.setcolorindex = 9;
option.setviewpoint = mean([x,y,z],1);
% create plot
scrsz = get(groot,'ScreenSize');
h2 = figure('Position',[1 scrsz(4)/32 scrsz(3)/3.5 scrsz(4)/2.4]);
view_nii(h2, qa, option);
option.command = 'update';
status2 = view_nii(h2, qa, option);
h2.MenuBar = 'figure';
set(gcf, 'color', 'w');

% Plot Tract Disconnection
% tract disconnection threshold for display
if ~isfield(cfg, 'tract_sdc_thresh')
    cfg.tract_sdc_thresh = 5;
elseif isfield(cfg, 'tract_sdc_thresh') && isempty(cfg.tract_sdc_thresh)
    cfg.tract_sdc_thresh = 5;
end
h3 = figure('Position', [550 scrsz(4)/32 scrsz(3)/2 scrsz(4)/2.4]);
td = load(fullfile(cfg.out_path, cfg.pat_id, 'Tract_Disconnection', [cfg.pat_id, '_percent_discon_tracts.mat']));
[sorted_td, sorted_ind] = sort(td.tract_discon, 'descend');
sorted_ind = sorted_ind(sorted_td >= cfg.tract_sdc_thresh);
b = bar(td.tract_discon(sorted_ind));
b.FaceColor = [0 0 0.8]; b.EdgeColor = [0 0 0.8];
set(gca, 'XtickLabel', td.tract_name(sorted_ind));
set(gca, 'Xtick', 1:1:length(sorted_ind));
set(gca, 'XtickLabelRotation', 45);
grid on;
set(gca, 'LineWidth', 1);
box off
title([cfg.pat_id ' - Affected White Matter Tracts']);
ylabel('% Disconnection');
xlabel('Tracts');
set(gcf, 'color', 'w');

% Plot parcel disconnection
% Plot network graph of direct disconnection
h4 = figure('Position', [550 scrsz(4)/1 scrsz(3)/2 scrsz(4)/2.4]);
% load patient SC matrix
spared = load(fullfile(cfg.out_path, cfg.pat_id, 'Parcel_Disconnection', [cfg.pat_id '_' cfg.file_suffix '_percent_parcel_spared_SC.mat']));
spared = spared.pct_spared_sc_matrix;
% load patient SDC
sdc = load(fullfile(cfg.out_path, cfg.pat_id, 'Parcel_Disconnection', [cfg.pat_id '_' cfg.file_suffix '_percent_parcel_SDC.mat']));
sdc = sdc.pct_sdc_matrix;
% load delta SSPL
dsspl = load(fullfile(cfg.out_path, cfg.pat_id, 'Parcel_SSPL', [cfg.pat_id '_' cfg.file_suffix '_delta_SSPL_matrix.mat']));
dsspl = dsspl.delta_sspl_matrix;
% load pcd
pcd = load(fullfile(cfg.out_path, cfg.pat_id, 'Parcel_Damage', [cfg.pat_id '_' cfg.file_suffix '_percent_damage.mat']));
pcd = pcd.pcd_vect;
% get coords for parcels (assuming 111 voxel dimensions and MNI space)
if isempty(cfg.parcel_coords) == 1
    coords = util_get_coords(cfg);
else
    coords = cfg.parcel_coords;
end
% threshold for displaying changes in SSPLs
if  isfield(cfg, 'delta_sspl_thresh') == 0
    cfg.delta_sspl_thresh = 75;
elseif isfield(cfg, 'delta_sspl_thresh') == 1 && isempty(cfg.delta_sspl_thresh) == 1
    cfg.delta_sspl_thresh = 75;
end
% threshold for removing SSPL increases for damaged parcels
if isfield(cfg, 'parcel_dmg_thresh') == 0;
    cfg.parcel_dmg_thresh = 100;
elseif isfield(cfg, 'parcel_dmg_thresh') == 1 && isempty(cfg.parcel_dmg_thresh) == 1
    cfg.parcel_dmg_thresh = 100;
end
% Get trajectories for graph brain
[X1,Y1,Z1] = adjacency_plot_und(spared, coords);
[X,Y,Z] = adjacency_plot_und(sdc, coords);
% Direct disconnection
subplot(1,2,1);
p1a = plot3(X, Y, Z, 'Marker', '.', 'MarkerSize', 30,  'MarkerEdgeColor', [0 0 0], 'Color', [0 0 1], 'LineWidth', .5);
p1a.Color(4) = 1;
hold on;
p1 = plot3(X1,Y1,Z1, 'Color', [.5 .5 .5], 'Marker', '.', 'MarkerSize', 25, 'MarkerEdgeColor', [0.5 0.5 0.5], 'LineWidth', 0.10, 'LineStyle', '-');
p1.Color(4) = 0.1;
view([2]);
axis('tight');
axis off
title('Direct Disconnections (All)');
% SSPL change
dsspl(sdc>0) = 0; % remove direct disconnections
temp = zeros(size(sdc)); % create temp matrix for masking
temp(pcd>=cfg.parcel_dmg_thresh,:)=1; temp(:,pcd>=cfg.parcel_dmg_thresh)=1; % create binary mask
dsspl(temp==1)=0; % mask dSSPL matrix
dsspl(isnan(dsspl))=0; % remove nans if there are any
dsspl(dsspl<prctile(dsspl(dsspl>0), cfg.delta_sspl_thresh))=0; % zero values below threshold
[X,Y,Z] = adjacency_plot_und(dsspl, coords);
subplot(1,2,2);
p2a = plot3(X, Y, Z, 'Marker', '.', 'MarkerSize', 30, 'MarkerEdgeColor', [0 0 0], 'Color', [0 0 1], 'LineWidth', .5);
p2a.Color(4) = 1;
hold on;
p2 = plot3(X1,Y1,Z1,'Color', [.5 .5 .5],  'Marker', '.', 'MarkerSize', 25, 'MarkerEdgeColor', [0.5 0.5 0.5], 'LineWidth', 0.10, 'LineStyle', '-');
p2.Color(4) = 0.1;
view(2);
axis('tight');
axis off
title(['Indirect Disconnections (Top ' num2str(100-cfg.delta_sspl_thresh) '%)'])
set(gcf, 'color', 'w')
end