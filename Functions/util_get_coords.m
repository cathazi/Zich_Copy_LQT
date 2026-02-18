function coords = util_get_coords(cfg)

% load parcels
my_img = load_nii(cfg.parcel_path);
my_img = my_img.img;
% get unique values
unique_v = unique(my_img);
unique_v = unique_v(unique_v > 0);

% loop through unique values and get coordinates in MNI
for i = 1:length(unique_v)
    temp2 = my_img;
    temp2(temp2 ~= unique_v(i)) = 0;
    temp2(temp2 > 0) =1;
    roi_inds = find(temp2);
    [x,y,z] = ind2sub(size(my_img), roi_inds);
    coords(i,:) = round(nanmean([x,y,z])) + [-92, -126, -72];
    
end

end