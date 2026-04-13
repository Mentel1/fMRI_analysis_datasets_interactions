clear all;

%% set parameters

threshold = 1;
anatFile = 'fMRI_ProcessingCodes/Component_Plot_Yang/SupportFiles/ch2bet_3x3x3.nii';
maskFile = 'resources/comm_mask_BSNIP_allPR.nii';

algo_names = {'RGCA','regIVA','tf_cIVAG','ar_cIVAG'};
algo_titles = {'RGCA','regIVA','tf-cIVA-G','ar-cIVA-G'};
J = length(algo_names);

conditions = {'All_subjects_zscore','HC','SZ','HC_minus_SZ','t_test_all','t_test_HC','t_test_SZ','2_sample_t_test_HC_SZ','2_sample_t_test_HC_SZ_higher_threshold'};
titles = {'All subjects','HC','SZ','HC - SZ','t-test All','t-test HC','t-test SZ','2-sample t-test HC SZ','2-sample t-test HC SZ, p < 0.05'};
C = length(conditions);

%% load data

load('results\pca_reduced_data\june_ica_parameter_info.mat')
load('resources/sub_info_BSNIP_allPR.mat')
mask_ind = sesInfo.mask_ind;
load("results/pca_reduced_data/BSNIP_groups.mat","groups");
clear sesInfo

ref_signals = icatb_read_data('resources/Neuromark_fMRI_1.0.nii',[],mask_ind);
ref_signals = ref_signals';
ref_signals = normalize(ref_signals, 2);

K = 98;
[P,T] = size(ref_signals);
M = 85;
maps = {};

for j = 1:J

    %% load the spatial components

    maps{j} = {};
    S = zeros(M,T,K);
    algo_name = algo_names{j};
%     for k = 1:K
%         comp_k = load(['results\' algo_name '\june_ica_c' num2str(k) '-1.mat'], 'ic','tc');
%         S_k = comp_k.ic;
%         S(:,:,k) = S_k;
%         clear S_k
%         clear comp_k
%     end 

    %% compute the maps
% 

%     S_mean = mean(S,3);
%     S_mean = zscore(S_mean,0,2);
%     maps{j}{1} = S_mean;
%     clear S_mean

%     S_mean_HC = mean(S(:,:,groups==0),3);
%     maps{j}{2} = S_mean_HC;
% 
%     S_mean_SZ = mean(S(:,:,groups==1),3);
%     maps{j}{3} = S_mean_SZ;
% 
%     S_mean_HC_minus_SZ = S_mean_HC - S_mean_SZ;
%     maps{j}{4} = S_mean_HC_minus_SZ;
%     clear S_mean_HC S_mean_SZ 
% 
% %     S = icatb_z_to_r(S);
%     S = zscore(S,0,2);
%     S = permute(S,[3,1,2]);
%     [~,~,~,stats] = ttest(S); %Le premier champ de l'output est la h_map
%     t_S = squeeze(stats.tstat);
%     maps{j}{5} = t_S;
% 
%     [~,~,~,stats] = ttest(S(groups==0,:,:));
%     t_S = squeeze(stats.tstat);
%     maps{j}{6} = t_S;
% 
%     [~,~,~,stats] = ttest(S(groups==1,:,:));
%     t_S = squeeze(stats.tstat);
%     maps{j}{7} = t_S;

%     [~,~,~,stats] = ttest2(S(groups==0,:,:),S(groups==1,:,:));
%     t_S = squeeze(stats.tstat);
%     maps{j}{8} = t_S;
% %     
%     S = zscore(S,0,2);
%     S = permute(S,[3,1,2]);
%     [M_stats,~,~,stats] = ttest2(S(groups==0,:,:),S(groups==1,:,:));
%     M_stats = squeeze(M_stats);
%     t_S = squeeze(stats.tstat);
%     maps{j}{9} = M_stats.*t_S;
%     clear t_S
end

% for i = 1:M
%     for c = 1:1 
%         close all
%         condition = conditions{c};
%         condition_title = titles{c};
% 
%         %% compute the climb of colors
%         maxvalue = 0;
%         for j = 1:J
%             map = maps{j}{c}(i,:);
%             maxvalue = max(maxvalue,max(abs(min(map)),abs(max(map))));
%         end
%         if i <= P && c == 1
%             maxvalue = max(maxvalue,max(abs(min(ref_signals(i,:))),abs(max(ref_signals(i,:)))));      
%         end
%         maxvalue = round(maxvalue);
%         for j = 1:J
%             map = maps{j}{c}(i,:);
%             algo_name = algo_names{j};
%             algo_title = algo_titles{j};
%             plot_maps(map,threshold,maxvalue,anatFile,maskFile);
%             title([algo_title ' Component ',num2str(i), ' ' condition_title], 'FontSize', 16)
%             txt = strcat(['results/' algo_name '/maps_' algo_name '/map_' condition '-c' num2str(i)]);
%             saveas(gcf,txt,'png')
%         end
        %% Plot references
%         if i <= P && c == 1
%             figure(i)
%             plot_maps(ref_signals(i,:),threshold,maxvalue,anatFile,maskFile);
%             title(['Reference ',num2str(i)], 'FontSize', 16)
%             txt = strcat('results\reference_maps\reference_',num2str(i),'_t1');
%             saveas(gcf,txt,'png')
%         end
%     end
% end




