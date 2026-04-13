%% create fncs matrices and correlations for violin plots
 
%% load the normalized references
load('results/ref_signals.mat','ref_signals')

%% define the dimensions

[P,V] = size(ref_signals);
N = 85;
K = 98;
T = 131;
algo_names = {'tf_cIVAG','RGCA','regIVA_G','ar_cIVAG'};

%% initialize the data structures
% S = zeros(N,V,K);
clean_fncs = zeros(N,N,K);
% spatial_fncs = zeros(N,N,K);
% M = zeros(P,K);
% mean_A_raw = zeros(N,K);
% M_free = zeros(N,P,K);

clear sesInfo

for j = 1:length(algo_names)
    algo_name = algo_names{j};
    for k = 1:K

        %% initialize the components
% 
        comp_k = load(['results/' algo_name '/Calibrated/june_ica_c' num2str(k) '-1.mat'], 'ic','tc');
%         S_k = comp_k.ic;
% 
        A_k = comp_k.tc;
%         S(:,:,k) = S_k;
        
%         comp_raw_k = load(['results\' algo_name '\june_ica_br' num2str(k) '.mat'], 'compSet');
%         A_raw_k = comp_raw_k.compSet.tc;

        %% compute the fncs and correlations

        clean_fncs(:,:,k) = corr(A(:,:,k));
%         spatial_fncs(:,:,k) = corr(S(:,:,k)');
%         for p = 1:P
%             M(p,k) = corr(ref_signals(p,:)',S(p,:,k)');
%             for n = 1:N
%                 M_free(n,p,k) = corr(ref_signals(p,:)',S(n,:,k)');
%             end
%         end
%         for n = 1:N
%             mean_A_raw(n,k) = mean(A_raw_k(n,:));
%         end
    end

    %% save the results

%     save(['results/' algo_name '/mean_A_raw.mat'],"mean_A_raw");
%     save(['results/' algo_name '/S.mat'],"S");
%     save(['results/' algo_name '/spatial_fncs.mat'],"spatial_fncs");
%     save(['results/' algo_name '/M.mat'],"M");
%     save(['results/' algo_name '/M_free.mat'],"M_free");
end


function compute_histograms(brain_maps,name)
[P,~] = size(brain_maps);
for p = 1:P
    rp0 = brain_maps(p,:);
    mask_ind = (rp0 ~= 0);
    rp = rp0(mask_ind);
    nPoints = ceil(length(rp)/10);
    hist_bins = linspace(min(rp), max(rp), nPoints);
    [dist,bins] = hist(rp, hist_bins);
    figure;
    bar(bins, dist);
    xlabel('Values of voxels');
    ylabel('Frequency');
    title(['Histogram of  ' name ' ' num2str(p)]);
    [mv, mind] = max(dist);
    disp(mv)
end
end

function compute_save_clean_fncs(filepath,A_k,process_param)


save(['results/' algo_name '/clean_fncs.mat'],"clean_fncs");
end

function process_timecourses(algo_names,dim)
arguments
    algo_names = {'tf_cIVAG','RGCA','regIVA_G','ar_cIVAG'};
    dim = [131,85,98]
end
%% prepare the parameters to clean the time courses

DETRENDNUMBER = 3; % for fmri
cutoff_frequency = 0.15;
minTR = 2.21;

%% clean the time course
[T,N,K] = dim;
A = zeros(T,N,K);

A(:,:,k) = icatb_despike_tc(A(:,:,k), minTR);
A(:,:,k) = icatb_detrend(A(:,:,k), 1, [], DETRENDNUMBER);
A(:,:,k) = icatb_filt_data(A(:,:,k), minTR, cutoff_frequency);

A(:,:,k) = A_k;

save(['results/' algo_name '/A.mat'],"A");


end
