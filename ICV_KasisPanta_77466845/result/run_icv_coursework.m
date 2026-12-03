%% ICV Coursework - Image and Video Processing
% Base MATLAB version. This script avoids Image Processing Toolbox functions


clear; close all; clc;

resultDir = fileparts(mfilename("fullpath"));
if resultDir == ""
    resultDir = pwd;
end
inputDir = fileparts(resultDir);

fprintf("Input folder : %s\n", inputDir);
fprintf("Result folder: %s\n", resultDir);

processImage1(inputDir, resultDir);
processImage2(inputDir, resultDir);
processImage3(inputDir, resultDir);
processImage4(inputDir, resultDir);
processImage5(inputDir, resultDir);
processImage6(inputDir, resultDir);
processImageSequence(inputDir, resultDir);
processVideo(inputDir, resultDir, "video1.avi", 15);
processVideo(inputDir, resultDir, "video2.avi", 15);

fprintf("\nAll available ICV files have been processed.\n");

%% Image sections
function processImage1(inputDir, resultDir)
    outDir = prepareFolder(resultDir, "Image1");
    img = readDoubleImage(fullfile(inputDir, "Image1.jpg"));
    gray = toGray(img);
    balanced = grayWorld(img);
    enhanced = enhanceContrastRGB(balanced);
    corners = harrisCorners(toGray(enhanced), 80);

    saveImage(img, fullfile(outDir, "01_original.jpg"));
    saveImage(balanced, fullfile(outDir, "02_colour_balanced.jpg"));
    saveImage(enhanced, fullfile(outDir, "03_colour_balanced_contrast.jpg"));
    saveHistogram(gray, fullfile(outDir, "04_grayscale_histogram.png"), "Image1 grayscale histogram");
    saveCornerFigure(enhanced, corners, fullfile(outDir, "05_harris_corner_detection.png"), "Image1 Harris corners");
    saveComparison(img, enhanced, fullfile(outDir, "06_original_vs_final.png"), "Image1 original vs final");
end

function processImage2(inputDir, resultDir)
    outDir = prepareFolder(resultDir, "Image2");
    img = readDoubleImage(fullfile(inputDir, "Imag2.JPG"));
    img = resizeNearest(img, 1200);
    blur = gaussianBlur(img, 2.0);
    sharp = clip01(img + 3.0 * (img - blur));
    smooth = gaussianBlur(sharp, 0.8);
    final = clip01(smooth + 1.0 * (smooth - gaussianBlur(smooth, 1.2)));

    saveImage(img, fullfile(outDir, "01_original.jpg"));
    saveImage(sharp, fullfile(outDir, "02_sharpened.jpg"));
    saveImage(smooth, fullfile(outDir, "03_sharpened_and_smoothed.jpg"));
    saveImage(final, fullfile(outDir, "04_final_enhanced.jpg"));
    saveComparison(img, final, fullfile(outDir, "05_original_vs_final.png"), "Image2 sharpening result");
end

function processImage3(inputDir, resultDir)
    outDir = prepareFolder(resultDir, "Image3");
    img = readDoubleImage(fullfile(inputDir, "Image3.bmp"));
    gray = toGray(img);
    gaussian = gaussianBlur(gray, 0.8);
    medianed = medianFilter2D(gray, 3);
    medianed = medianFilter2D(medianed, 3);
    final = stretchContrast(medianed);

    saveImage(gray, fullfile(outDir, "01_original_noisy.png"));
    saveImage(gaussian, fullfile(outDir, "02_gaussian_filter.png"));
    saveImage(medianed, fullfile(outDir, "03_median_filter.png"));
    saveImage(final, fullfile(outDir, "04_final_median_contrast.png"));
    saveHistogram(gray, fullfile(outDir, "05_noisy_histogram.png"), "Image3 noisy histogram");
    saveComparison(gray, final, fullfile(outDir, "06_original_vs_final.png"), "Image3 noise reduction");
end

function processImage4(inputDir, resultDir)
    outDir = prepareFolder(resultDir, "Image4");
    img = resizeNearest(readDoubleImage(fullfile(inputDir, "Image4.jpg")), 1200);
    gray = toGray(img);
    edges = sobelEdges(gray);
    illumination = gaussianBlur(gray, 12);
    mask = gray > otsuThreshold(gray);
    denoised = gaussianBlur(img, 0.8);
    gammaCorrected = denoised .^ 0.8;
    final = enhanceContrastRGB(gammaCorrected);

    saveImage(img, fullfile(outDir, "01_original.jpg"));
    saveImage(gray, fullfile(outDir, "02_grayscale.png"));
    saveHistogram(gray, fullfile(outDir, "03_intensity_histogram.png"), "Image4 intensity histogram");
    saveImage(edges, fullfile(outDir, "04_sobel_edges.png"));
    saveImage(normalise01(illumination), fullfile(outDir, "05_estimated_illumination.png"));
    saveImage(mask, fullfile(outDir, "06_otsu_segmentation_mask.png"));
    saveImage(final, fullfile(outDir, "07_enhanced_image.jpg"));
    saveComparison(img, final, fullfile(outDir, "08_original_vs_final.png"), "Image4 original vs enhanced");
    saveMetrics(gray, toGray(final), fullfile(outDir, "09_metrics.txt"));
end

function processImage5(inputDir, resultDir)
    outDir = prepareFolder(resultDir, "Image5");
    img = resizeNearest(readDoubleImage(fullfile(inputDir, "Image5.jpg")), 1200);
    gray = toGray(img);
    edges = sobelEdges(gray);
    illumination = gaussianBlur(gray, 12);
    mask = gray > otsuThreshold(gray);
    cleaned = gaussianBlur(img, 0.7);
    contrast = enhanceContrastRGB(cleaned);
    final = clip01(contrast + 1.2 * (contrast - gaussianBlur(contrast, 1.1)));

    saveImage(img, fullfile(outDir, "01_original.jpg"));
    saveImage(gray, fullfile(outDir, "02_grayscale.png"));
    saveHistogram(gray, fullfile(outDir, "03_intensity_histogram.png"), "Image5 intensity histogram");
    saveImage(edges, fullfile(outDir, "04_sobel_edges.png"));
    saveImage(normalise01(illumination), fullfile(outDir, "05_estimated_illumination.png"));
    saveImage(mask, fullfile(outDir, "06_otsu_segmentation_mask.png"));
    saveImage(cleaned, fullfile(outDir, "07_cleaned_image.jpg"));
    saveImage(final, fullfile(outDir, "08_final_enhanced.jpg"));
    saveComparison(img, final, fullfile(outDir, "09_original_vs_final.png"), "Image5 original vs enhanced");
    saveMetrics(gray, toGray(final), fullfile(outDir, "10_metrics.txt"));
end

function processImage6(inputDir, resultDir)
    outDir = prepareFolder(resultDir, "Image6");
    img = readDoubleImage(fullfile(inputDir, "Image6.jpg"));
    gray = toGray(img);
    histEq = histEqualise(gray);
    contrastStretch = stretchContrast(gray);
    edges = sobelEdges(gray);
    fftImg = fftshift(fft2(gray));
    mag = log(1 + abs(fftImg));
    phase = angle(fftImg);
    localContrast = localStd(gray, 9);
    localEntropyApprox = localStd(histEqualise(gray), 9);
    dehazed = stretchContrastRGB(img);
    final = clip01(dehazed + 0.8 * (dehazed - gaussianBlur(dehazed, 1.0)));

    saveImage(img, fullfile(outDir, "01_original_colour.jpg"));
    saveRGBHistogram(img, fullfile(outDir, "02_colour_histograms.png"), "Image6 colour histograms");
    saveImage(gray, fullfile(outDir, "03_grayscale.png"));
    saveImage(histEq, fullfile(outDir, "04_histogram_equalisation.png"));
    saveImage(contrastStretch, fullfile(outDir, "05_contrast_stretch.png"));
    saveComparison(histEq, contrastStretch, fullfile(outDir, "06_hist_eq_vs_contrast_stretch.png"), "Image6 contrast methods");
    saveImage(edges, fullfile(outDir, "07_sobel_edges.png"));
    saveImage(normalise01(mag), fullfile(outDir, "08_fft_magnitude_spectrum.png"));
    saveImage(normalise01(phase), fullfile(outDir, "09_fft_phase_spectrum.png"));
    saveImage(normalise01(localContrast), fullfile(outDir, "10_local_contrast.png"));
    saveImage(normalise01(localEntropyApprox), fullfile(outDir, "11_local_entropy_approx.png"));
    saveHistogram(max(img, [], 3) - min(img, [], 3), fullfile(outDir, "12_saturation_histogram.png"), "Image6 saturation histogram");
    saveHistogram(toGray(img), fullfile(outDir, "13_brightness_histogram.png"), "Image6 brightness histogram");
    saveImage(final, fullfile(outDir, "14_final_enhanced.jpg"));
    saveComparison(img, final, fullfile(outDir, "15_original_vs_final.png"), "Image6 original vs final");
end

%% Sequence and video sections
function processImageSequence(inputDir, resultDir)
    outDir = prepareFolder(resultDir, "ImageSequence_from_video2");
    videoPath = fullfile(resultDir, "video2", "video2_converted.mp4");
    if ~exist(videoPath, "file")
        videoPath = fullfile(inputDir, "video2.avi");
    end
    processFrames(videoPath, outDir, 30, 'sequence');
end

function processVideo(inputDir, resultDir, fileName, step)
    [~, baseName, ~] = fileparts(fileName);
    outDir = prepareFolder(resultDir, baseName);
    convertedPath = fullfile(outDir, [char(baseName) '_converted.mp4']);
    if exist(convertedPath, "file")
        saved = processFrames(convertedPath, outDir, step, char(baseName));
    else
        saved = processFrames(fullfile(inputDir, fileName), outDir, step, char(baseName));
    end
    if saved == 0
        extractedDir = fullfile(outDir, "vlc_frames");
        if exist(extractedDir, "dir")
            processExtractedFrameImages(extractedDir, outDir, char(baseName));
        end
    end
end

function saved = processFrames(videoPath, outDir, step, label)
    label = char(label);
    try
        reader = VideoReader(videoPath);
    catch ME
        summaryText = sprintf('MATLAB could not decode this video file.\nFile: %s\nReason: %s\nThe image/video script continues for the remaining files. If this video must be processed, convert it to MP4/H.264 first, then rerun this script.\n', ...
            char(videoPath), ME.message);
        writeText(fullfile(outDir, "processing_summary.txt"), summaryText);
        fprintf("Skipped video because MATLAB could not decode it: %s\n", videoPath);
        saved = 0;
        return;
    end
    index = 0;
    saved = 0;
    while hasFrame(reader)
        index = index + 1;
        frame = readFrame(reader);
        frame = double(frame) / 255;
        if mod(index - 1, step) ~= 0
            continue;
        end
        saved = saved + 1;

        gray = toGray(frame);
        claheApprox = histEqualise(gray);
        filtered = medianFilter2D(claheApprox, 3);
        sharp = clip01(filtered + 1.1 * (filtered - gaussianBlur(filtered, 1.0)));
        topHatApprox = clip01(sharp - gaussianBlur(sharp, 5));
        grad = sobelMagnitude(sharp);
        binary = grad > otsuThreshold(grad);

        prefix = sprintf('%s_frame_%03d', label, index);
        saveImage(frame, fullfile(outDir, [prefix '_01_original.jpg']));
        saveImage(gray, fullfile(outDir, [prefix '_02_grayscale.png']));
        saveImage(claheApprox, fullfile(outDir, [prefix '_03_histogram_equalised.png']));
        saveImage(filtered, fullfile(outDir, [prefix '_04_median_filtered.png']));
        saveImage(sharp, fullfile(outDir, [prefix '_05_unsharp_mask.png']));
        saveImage(topHatApprox, fullfile(outDir, [prefix '_06_top_hat_approx.png']));
        saveImage(normalise01(grad), fullfile(outDir, [prefix '_07_gradient.png']));
        saveImage(binary, fullfile(outDir, [prefix '_08_binary_mask.png']));
        saveMontage({frame, gray, claheApprox, filtered, sharp, topHatApprox, normalise01(grad), binary}, ...
            fullfile(outDir, [prefix '_09_processing_steps.png']), sprintf("%s processed frame %03d", label, index));

        if saved >= 8
            break;
        end
    end
    writeText(fullfile(outDir, "processing_summary.txt"), sprintf("Processed %d sampled frames from %s using every %dth frame.\n", saved, videoPath, step));
end

function processExtractedFrameImages(extractedDir, outDir, label)
    frameFiles = dir(fullfile(extractedDir, "*.png"));
    if isempty(frameFiles)
        return;
    end
    saved = 0;
    for i = 1:min(8, numel(frameFiles))
        saved = saved + 1;
        frame = readDoubleImage(fullfile(extractedDir, frameFiles(i).name));
        gray = toGray(frame);
        claheApprox = histEqualise(gray);
        filtered = medianFilter2D(claheApprox, 3);
        sharp = clip01(filtered + 1.1 * (filtered - gaussianBlur(filtered, 1.0)));
        topHatApprox = clip01(sharp - gaussianBlur(sharp, 5));
        grad = sobelMagnitude(sharp);
        binary = grad > otsuThreshold(grad);

        prefix = sprintf('%s_vlc_frame_%03d', label, saved);
        saveImage(frame, fullfile(outDir, [prefix '_01_original.jpg']));
        saveImage(gray, fullfile(outDir, [prefix '_02_grayscale.png']));
        saveImage(claheApprox, fullfile(outDir, [prefix '_03_histogram_equalised.png']));
        saveImage(filtered, fullfile(outDir, [prefix '_04_median_filtered.png']));
        saveImage(sharp, fullfile(outDir, [prefix '_05_unsharp_mask.png']));
        saveImage(topHatApprox, fullfile(outDir, [prefix '_06_top_hat_approx.png']));
        saveImage(normalise01(grad), fullfile(outDir, [prefix '_07_gradient.png']));
        saveImage(binary, fullfile(outDir, [prefix '_08_binary_mask.png']));
        saveMontage({frame, gray, claheApprox, filtered, sharp, topHatApprox, normalise01(grad), binary}, ...
            fullfile(outDir, [prefix '_09_processing_steps.png']), sprintf('%s VLC extracted frame %03d', label, saved));
    end
    writeText(fullfile(outDir, "processing_summary.txt"), sprintf("Processed %d VLC-extracted frames from %s after direct video decoding produced zero frames.\n", saved, extractedDir));
end

%% Helper functions
function outDir = prepareFolder(resultDir, name)
    outDir = fullfile(resultDir, name);
    if ~exist(outDir, "dir")
        mkdir(outDir);
    end
end

function img = readDoubleImage(pathName)
    raw = imread(pathName);
    img = double(raw);
    if max(img(:)) > 1
        img = img / 255;
    end
end

function gray = toGray(img)
    if ndims(img) == 2
        gray = img;
    else
        gray = 0.2989 * img(:, :, 1) + 0.5870 * img(:, :, 2) + 0.1140 * img(:, :, 3);
    end
    gray = clip01(gray);
end

function out = resizeNearest(img, maxEdge)
    [h, w, c] = size(img);
    scale = maxEdge / max(h, w);
    if scale >= 1
        out = img;
        return;
    end
    newH = max(1, round(h * scale));
    newW = max(1, round(w * scale));
    rows = round(linspace(1, h, newH));
    cols = round(linspace(1, w, newW));
    out = zeros(newH, newW, c);
    for channel = 1:c
        tmp = img(:, :, channel);
        out(:, :, channel) = tmp(rows, cols);
    end
end

function out = grayWorld(img)
    means = squeeze(mean(mean(img, 1), 2));
    target = mean(means);
    out = img;
    for channel = 1:size(img, 3)
        out(:, :, channel) = img(:, :, channel) * target / max(means(channel), eps);
    end
    out = clip01(out);
end

function out = enhanceContrastRGB(img)
    out = img;
    if ndims(img) == 2
        out = histEqualise(img);
        return;
    end
    gray = histEqualise(toGray(img));
    oldGray = max(toGray(img), 0.02);
    ratio = gray ./ oldGray;
    for channel = 1:3
        out(:, :, channel) = img(:, :, channel) .* ratio;
    end
    out = clip01(out);
end

function out = stretchContrastRGB(img)
    out = img;
    for channel = 1:size(img, 3)
        out(:, :, channel) = stretchContrast(img(:, :, channel));
    end
    out = clip01(out);
end

function out = gaussianBlur(img, sigma)
    radius = max(1, ceil(3 * sigma));
    x = -radius:radius;
    kernel = exp(-(x .^ 2) / (2 * sigma ^ 2));
    kernel = kernel / sum(kernel);
    out = img;
    if ndims(img) == 2
        out = conv2(conv2(img, kernel, "same"), kernel', "same");
    else
        for channel = 1:size(img, 3)
            out(:, :, channel) = conv2(conv2(img(:, :, channel), kernel, "same"), kernel', "same");
        end
    end
    out = clip01(out);
end

function out = medianFilter2D(img, windowSize)
    pad = floor(windowSize / 2);
    padded = padReplicate(img, pad);
    out = zeros(size(img));
    for row = 1:size(img, 1)
        for col = 1:size(img, 2)
            block = padded(row:row + 2 * pad, col:col + 2 * pad);
            out(row, col) = median(block(:));
        end
    end
end

function padded = padReplicate(img, pad)
    if pad == 0
        padded = img;
        return;
    end
    padded = zeros(size(img, 1) + 2 * pad, size(img, 2) + 2 * pad);
    padded(pad + 1:end - pad, pad + 1:end - pad) = img;
    padded(1:pad, pad + 1:end - pad) = repmat(img(1, :), pad, 1);
    padded(end - pad + 1:end, pad + 1:end - pad) = repmat(img(end, :), pad, 1);
    padded(:, 1:pad) = repmat(padded(:, pad + 1), 1, pad);
    padded(:, end - pad + 1:end) = repmat(padded(:, end - pad), 1, pad);
end

function out = histEqualise(img)
    img = clip01(img);
    bins = 256;
    idx = min(bins, max(1, floor(img * (bins - 1)) + 1));
    counts = accumarray(idx(:), 1, [bins 1]);
    cdf = cumsum(counts) / numel(img);
    out = reshape(cdf(idx), size(img));
end

function out = stretchContrast(img)
    lo = percentileValue(img(:), 1);
    hi = percentileValue(img(:), 99);
    out = clip01((img - lo) / max(hi - lo, eps));
end

function value = percentileValue(values, percent)
    values = sort(values(:));
    index = max(1, min(numel(values), round(percent / 100 * numel(values))));
    value = values(index);
end

function threshold = otsuThreshold(img)
    img = clip01(img);
    bins = 256;
    idx = min(bins, max(1, floor(img * (bins - 1)) + 1));
    counts = accumarray(idx(:), 1, [bins 1]);
    p = counts / sum(counts);
    omega = cumsum(p);
    mu = cumsum(p .* (1:bins)');
    muTotal = mu(end);
    sigmaB = (muTotal * omega - mu) .^ 2 ./ max(omega .* (1 - omega), eps);
    [~, k] = max(sigmaB);
    threshold = (k - 1) / (bins - 1);
end

function edges = sobelEdges(img)
    mag = sobelMagnitude(img);
    edges = mag > max(0.08, otsuThreshold(normalise01(mag)));
end

function mag = sobelMagnitude(img)
    sx = [-1 0 1; -2 0 2; -1 0 1];
    sy = sx';
    gx = conv2(img, sx, "same");
    gy = conv2(img, sy, "same");
    mag = sqrt(gx .^ 2 + gy .^ 2);
end

function out = localStd(img, windowSize)
    kernel = ones(windowSize) / (windowSize ^ 2);
    meanImg = conv2(img, kernel, "same");
    meanSq = conv2(img .^ 2, kernel, "same");
    out = sqrt(max(meanSq - meanImg .^ 2, 0));
end

function pts = harrisCorners(gray, count)
    gray = double(gray);
    sx = [-1 0 1; -2 0 2; -1 0 1];
    sy = sx';
    ix = conv2(gray, sx, "same");
    iy = conv2(gray, sy, "same");
    ix2 = gaussianBlur(ix .^ 2, 1.0);
    iy2 = gaussianBlur(iy .^ 2, 1.0);
    ixy = gaussianBlur(ix .* iy, 1.0);
    k = 0.04;
    response = (ix2 .* iy2 - ixy .^ 2) - k * (ix2 + iy2) .^ 2;
    response(response < 0) = 0;
    [~, order] = sort(response(:), "descend");
    order = order(1:min(count, numel(order)));
    [y, x] = ind2sub(size(gray), order);
    pts = [x y];
end

function saveImage(img, pathName)
    imwrite(clip01(img), char(pathName));
end

function saveHistogram(img, pathName, figTitle)
    fig = figure("Visible", "off", "Color", "white");
    histogram(img(:), 256, "FaceColor", [0.2 0.2 0.2], "EdgeColor", "none");
    title(figTitle);
    xlabel("Intensity"); ylabel("Pixels");
    exportgraphics(fig, pathName, "Resolution", 150);
    close(fig);
end

function saveRGBHistogram(img, pathName, figTitle)
    fig = figure("Visible", "off", "Color", "white");
    hold on;
    histogram(img(:, :, 1), 256, "FaceColor", "r", "EdgeColor", "none", "FaceAlpha", 0.35);
    histogram(img(:, :, 2), 256, "FaceColor", "g", "EdgeColor", "none", "FaceAlpha", 0.35);
    histogram(img(:, :, 3), 256, "FaceColor", "b", "EdgeColor", "none", "FaceAlpha", 0.35);
    title(figTitle);
    legend("Red", "Green", "Blue");
    exportgraphics(fig, pathName, "Resolution", 150);
    close(fig);
end

function saveComparison(original, final, pathName, figTitle)
    fig = figure("Visible", "off", "Color", "white");
    tiledlayout(fig, 1, 2, "Padding", "compact", "TileSpacing", "compact");
    nexttile; showImage(original); title("Original");
    nexttile; showImage(final); title("Processed");
    sgtitle(figTitle);
    exportgraphics(fig, pathName, "Resolution", 150);
    close(fig);
end

function saveCornerFigure(img, points, pathName, figTitle)
    fig = figure("Visible", "off", "Color", "white");
    showImage(img); hold on;
    plot(points(:, 1), points(:, 2), "r+", "MarkerSize", 5);
    title(figTitle);
    exportgraphics(fig, pathName, "Resolution", 150);
    close(fig);
end

function saveMontage(images, pathName, figTitle)
    fig = figure("Visible", "off", "Color", "white");
    tiledlayout(fig, 2, 4, "Padding", "compact", "TileSpacing", "compact");
    labels = ["Original", "Gray", "Hist Eq", "Median", "Sharp", "Top-hat", "Gradient", "Binary"];
    for i = 1:numel(images)
        nexttile;
        showImage(images{i});
        title(labels(i));
    end
    sgtitle(figTitle);
    exportgraphics(fig, pathName, "Resolution", 150);
    close(fig);
end

function showImage(img)
    if ndims(img) == 2
        imagesc(clip01(img)); colormap gray;
    else
        image(clip01(img));
    end
    axis image off;
end

function saveMetrics(originalGray, finalGray, pathName)
    originalGray = clip01(originalGray);
    finalGray = clip01(finalGray);
    mseValue = mean((originalGray(:) - finalGray(:)) .^ 2);
    if mseValue == 0
        psnrValue = Inf;
    else
        psnrValue = 10 * log10(1 / mseValue);
    end
    c1 = 0.01 ^ 2;
    c2 = 0.03 ^ 2;
    mux = mean(originalGray(:)); muy = mean(finalGray(:));
    sigx = var(originalGray(:)); sigy = var(finalGray(:));
    sigxy = mean((originalGray(:) - mux) .* (finalGray(:) - muy));
    ssimValue = ((2 * mux * muy + c1) * (2 * sigxy + c2)) / ((mux ^ 2 + muy ^ 2 + c1) * (sigx + sigy + c2));
    writeText(pathName, sprintf("MSE: %.6f\nPSNR: %.4f dB\nSSIM approximation: %.4f\n", mseValue, psnrValue, ssimValue));
end

function out = normalise01(img)
    img = double(img);
    out = (img - min(img(:))) / max(max(img(:)) - min(img(:)), eps);
end

function out = clip01(img)
    out = min(max(double(img), 0), 1);
end

function writeText(pathName, textValue)
    fid = fopen(pathName, "w");
    fprintf(fid, "%s", textValue);
    fclose(fid);
end
