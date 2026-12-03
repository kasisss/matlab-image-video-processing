#### Image & Video Processing Pipeline (Advanced Computer Vision)

An end-to-end computer vision and image enhancement pipeline developed in **MATLAB R2025b**. This project diagnoses distinct visual artifacts across six degraded images and two surveillance video sequences, applying targeted spatial filtering, color correction, and segmentation algorithms to recover structural details without relying on external Image Processing Toolboxes. 

#### Key Techniques & Pipeline Architecture

#### 1. Image Restoration & Enhancement

* **Color Constancy (Image1.jpg):** Corrected severe green channel dominance and uneven illumination using **Gray-World channel equalization**, histogram contrast enhancement, and **Harris corner detection** to verify structural edge recovery.
* **Defocus Deblurring (Imag2.JPG):** Applied multi-stage **unsharp masking** (25% boost, edge smoothing, 50% sharpening) to improve subject delineation while controlling ringing artifacts.
* **Impulse Noise Removal (Image3.bmp):** Suppressed heavy salt-and-pepper noise using iterative **3×3 median filtering** paired with contrast stretching to preserve license plate and vehicle boundaries.
* **Low-Light & High-Contrast Enhancement (Image4.jpg):** Lifted underexposed foreground details via **Gaussian denoising** and **gamma correction**, evaluated quantitatively using **MSE, PSNR, and SSIM** metrics.
* **Motion Blur Mitigation (Image5.jpg):** Enhanced local contrast and perceptual clarity of moving subjects against static architecture using **Sobel edge maps**, **Otsu thresholding**, and mild unsharp masking.
* **Atmospheric Dehazing (Image6.jpg):** Restored tonal separation and visibility in hazy outdoor scenes through per-channel **color histogram stretching**.

#### 2. Video & Image Sequence Analysis (video1.avi, video2.avi)

* **Codec Transcoding & Frame Sampling:** Used **VLC Media Player** to overcome proprietary AVI decoding limits by transcoding video2.avi to MP4 and extracting key frames from video1.avi.
* **Frame-by-Frame Feature Extraction:** Built a standardized multi-stage pipeline (Grayscale → Histogram Equalization → Median Filter → Unsharp Mask → Top-Hat Enhancement → Gradient Magnitude → Binary Masking) to isolate vehicle outlines and parking bay boundaries.

#### Tools & Technologies

* **Core Environment:** MATLAB R2025b (macOS)
* **Media Pre-processing:** VLC Media Player (AVI-to-MP4 transcoding & frame extraction)
* **Algorithms Implemented:** Gray-World Color Balancing, Histogram Equalization, Median & Gaussian Filtering, Unsharp Masking, Gamma Correction, Sobel Edge Detection, Harris Corner Detection, Otsu Thresholding, Top-Hat & Gradient Manipulation.

#### Repository Structure

* run_icv_coursework.m – Main MATLAB script executing the diagnostic and processing pipelines.
* result/Image1 – result/Image6 – Original inputs, intensity histograms, edge maps, comparison montages, and quantitative metric logs.
* result/video1 & result/video2 – Multi-step frame processing montages.
* result/ImageSequence_from_video2 – Sampled temporal sequence outputs (every 30th frame).
