%% extract, normalize and save references
load('results/pca_reduced_data/june_ica_parameter_info.mat')
mask_ind = sesInfo.mask_ind;

ref_signals = icatb_read_data('resources/Neuromark_fMRI_1.0.nii',[],mask_ind);
ref_signals = ref_signals';
ref_signals = normalize(ref_signals, 2);
save('results/ref_signals.mat','ref_signals');