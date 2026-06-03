clear;
clc;
close all;

%% 1. Read Image

img = imread('wear_image.jpeg');

if size(img,3)==3
    gray = rgb2gray(img);
else
    gray = img;
end

%% 2. CLAHE Enhancement

clahe_img = adapthisteq(gray,...
    'ClipLimit',0.02,...
    'Distribution','rayleigh');

%% 3. Noise Reduction

clahe_img = medfilt2(clahe_img,[3 3]);

%% 4. Otsu Thresholding

level = graythresh(clahe_img);

wear_mask = imbinarize(clahe_img,level);

%% 5. Morphological Cleaning

wear_mask = bwareaopen(wear_mask,100);

wear_mask = imclose(wear_mask,...
    strel('disk',8));

wear_mask = imfill(wear_mask,'holes');

wear_mask = bwareafilt(wear_mask,1);

%% 6. Marker Controlled Watershed

D = -bwdist(~wear_mask);

mask = imextendedmin(D,2);

D2 = imimposemin(D,mask);

L = watershed(D2);

wear_ws = wear_mask;

wear_ws(L==0) = 0;

wear_ws = bwareafilt(wear_ws,1);

%% 7. Wear Measurement

stats = regionprops(wear_ws,...
    'BoundingBox',...
    'Area',...
    'MajorAxisLength',...
    'MinorAxisLength');

if isempty(stats)

    warning('No wear region detected.');

    VB_pixel = 0;
    VB_max = 0;

else

    areas = [stats.Area];

    [~,idx] = max(areas);

    bbox = stats(idx).BoundingBox;

    VB_pixel = bbox(4);

    pixel_to_mm = 0.005;

    VB_max = VB_pixel * pixel_to_mm;

end

%% 8. Results

fprintf('\n');
fprintf('===============================\n');
fprintf('FLANK WEAR ANALYSIS RESULTS\n');
fprintf('===============================\n');
fprintf('Wear Width = %.2f pixels\n',VB_pixel);
fprintf('VBmax      = %.4f mm\n',VB_max);
fprintf('===============================\n');

%% 9. IEEE Figure

figure('Name','IEEE Paper Figures',...
    'Position',[100 100 1500 450]);

subplot(1,5,1)
imshow(img)
title('1. Original Image','FontWeight','bold')

subplot(1,5,2)
imshow(gray)
title('2. Grayscale','FontWeight','bold')

subplot(1,5,3)
imshow(clahe_img)
title('3. CLAHE Enhanced','FontWeight','bold')

subplot(1,5,4)
imshow(wear_mask)
title('4. Otsu + Morphology','FontWeight','bold')

subplot(1,5,5)
imshow(labeloverlay(img,wear_ws,...
    'Transparency',0.4))
title('5. Proposed CLAHE-Watershed','FontWeight','bold')

%% FIGURE 1 - Original Image

figure('Name','Figure 1 - Original',...
    'Position',[100 100 900 700]);

imshow(img)
title('Original Tool Image','FontSize',16,'FontWeight','bold')

saveas(gcf,'Fig1_Original.png')

%% FIGURE 2 - Grayscale

figure('Name','Figure 2 - Grayscale',...
    'Position',[100 100 900 700]);

imshow(gray)
title('Grayscale Image','FontSize',16,'FontWeight','bold')

saveas(gcf,'Fig2_Grayscale.png')

%% FIGURE 3 - CLAHE

figure('Name','Figure 3 - CLAHE',...
    'Position',[100 100 900 700]);

imshow(clahe_img)
title('CLAHE Enhanced Image','FontSize',16,'FontWeight','bold')

saveas(gcf,'Fig3_CLAHE.png')

%% FIGURE 4 - Otsu + Morphology

figure('Name','Figure 4 - Otsu',...
    'Position',[100 100 900 700]);

imshow(wear_mask)
title('Otsu Thresholding + Morphology','FontSize',16,'FontWeight','bold')

saveas(gcf,'Fig4_Otsu.png')

%% FIGURE 5 - Watershed Result

figure('Name','Figure 5 - Watershed',...
    'Position',[100 100 900 700]);

imshow(wear_ws)
title('Marker Controlled Watershed','FontSize',16,'FontWeight','bold')

saveas(gcf,'Fig5_Watershed.png')

%% FIGURE 6 - Final Overlay

figure('Name','Figure 6 - Final Detection',...
    'Position',[100 100 900 700]);

imshow(labeloverlay(img,wear_ws,...
    'Transparency',0.4))

title('Detected Flank Wear Region',...
    'FontSize',16,...
    'FontWeight','bold')

saveas(gcf,'Fig6_Overlay.png')

%% FIGURE 7 - Measurement

figure('Name','Figure 7 - Measurement',...
    'Position',[100 100 900 700]);

imshow(img)
hold on

if ~isempty(stats)

    rectangle(...
        'Position',bbox,...
        'EdgeColor','red',...
        'LineWidth',3)

    text(...
        bbox(1),...
        bbox(2)-15,...
        sprintf('VB_{max}=%.3f mm',VB_max),...
        'Color','yellow',...
        'FontSize',16,...
        'FontWeight','bold')

end

title('Automatic Flank Wear Measurement',...
    'FontSize',16,...
    'FontWeight','bold')

hold off

saveas(gcf,'Fig7_Measurement.png')