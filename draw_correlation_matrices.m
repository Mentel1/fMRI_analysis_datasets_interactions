clear
close all

tStart = tic;
% algo_names = {'RGCA','regIVA','tf_cIVAG','ar_cIVAG'};
% algo_titles = {'RGCA','regIVA','tf-cIVA-G','ar-cIVA-G'};
algo_names = 'PALM_IVA_G';
algo_titles = 'PALM-IVA-G';
J = length(algo_names);

conditions = {'All_subjects','HC_minus_SZ','2_sample_t_test_HC_SZ'};
titles = {'All subjects','HC - SZ','2-sample t-test HC SZ'};
C = length(conditions);

load('results\pca_reduced_data\june_ica_parameter_info.mat')
load('resources/sub_info_BSNIP_allPR.mat')
mask_ind = sesInfo.mask_ind;
load("results/pca_reduced_data/BSNIP_groups.mat","groups");
clear sesInfo

ref_signals = icatb_read_data('resources/Neuromark_fMRI_1.0.nii',[],mask_ind);
ref_signals = ref_signals';
ref_signals = normalize(ref_signals, 2);

N = 85;
[R,T] = size(ref_signals); %# of references, # of samples
K = 98;

% load(['results/' algo_name '/mean_A_raw.mat'],"mean_A_raw");
% x = mean_A_raw(:,groups==1)';
% y = mean_A_raw(:,groups==0)';

%% define the colors and domains

c =  [0.45, 0.80, 0.69;...
      0.98, 0.40, 0.35;...
      0.25, 0.30, 0.79;...
      0.90, 0.70, 0.30]; 

SC = [1, 2, 3, 4, 5]; % 1 2 5
AU = [6, 7];
SM = [8, 9, 10, 11, 12, 13, 14, 15, 16]; % 8 9 14
VI = [17, 18, 19, 20, 21, 22, 23, 24, 25]; % 17 20 24
CC = [26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42]; % 28 32 36
DMN = [43, 44, 45, 46, 47, 48, 49]; % 46 48 49
CB = [50, 51, 52, 53]; % 51 52 53
Free = 54:85;
domains = {SC,AU,SM,VI,CC,DMN,CB,Free};
domain_names = {'SC','AU','SM','VI','CC','DMN','CB','Free'};


%% prepare data for the correlation matrices

for j = 1:J
    algo_name = algo_names{j};
    algo_title = algo_titles{j};
    maps{j} = {};
%     N = 85;
%     if ismember(algo_name,{'RGCA','regIVA'})
%         N = 53;
%     end

    %% compute statistics of the correlations

    load(['results/' algo_name '/M_free.mat'],"M_free");
    M_free = abs(M_free);
    M_sz_free = M_free(:,:,groups==1);
    M_hc_free = M_free(:,:,groups==0);
    M_average = mean(M_free,3);
    maps{j}{1} = M_average;
    M_diff = mean(M_hc_free,3) - mean(M_sz_free,3);
    maps{j}{2} = M_diff;
    [H_ttest,~,~,M_ttest] = ttest2(permute(M_hc_free,[3,1,2]),permute(M_sz_free,[3,1,2]));
    maps{j}{3} = squeeze(M_ttest.tstat).*squeeze(H_ttest);
    H_kstest = zeros(N,R);
    for r = 1:R
        for i = 1:N
            [H_kstest(i,r),~,~] = kstest2(squeeze(M_hc_free(i,r,:)),squeeze(M_sz_free(i,r,:)));

        end
    end
end

for c = 1:C
    condition = conditions{c};
    condition_title = titles{c};

    %% compute the climb of colors

    Clim = 0;
    for j = 1:J
        map = maps{j}{c};
        max_map = max(map);
        max_max_map = max(max_map);
        Clim = max(Clim,max_max_map);
    end
    for j = 1:J
     %% Draw figure 
        gH = figure('color',[0 0 0]+0.9);
        set(gH, 'resize', 'on')      
        map = maps{j}{c}; 
        sh = axes('parent', gH, 'units', 'normalized', 'position', [0.1, 0.1, 0.8, 0.8]);
        CLIM = [-Clim,Clim];    
        icatb_simtb_pcolor(1:85,1:R,map');
        set(sh, 'clim', CLIM); axis ij
%         ch = get(sh, 'Children');
%         set(ch(find(strcmp(get(ch, 'Type'),'line'))), 'Color', 'k');
        colormap(whitejet(128));
        set(gcf,'color','w');
        C = colorbar;
        C.FontSize = 18;
     %% Add domain labels
%         D = length(domains);
%         for dom = 1:D
%             comps_dom = domains{dom};
%             x_pos = comps_dom(end)+0.5;
%             xline(x_pos, '-', 'Color', 'k', 'LineWidth', 2, ...
%            'HandleVisibility', 'off');
%             x_pos_label = (comps_dom(1) + comps_dom(end))*0.5;
%             y_pos_label = 57;
%             text(x_pos_label, y_pos_label, domain_names{dom}, 'Color', 'k', 'FontSize', 16, 'HorizontalAlignment','center','rotation',15,'fontweight','bold');
%         end
%         for dom = 1:D-1
%             comps_dom = domains{dom};
%             y_pos = comps_dom(end)+0.5;
%             yline(y_pos, '-', 'Color', 'k', 'LineWidth', 2, ...
%            'HandleVisibility', 'off');
%             y_pos_label = (comps_dom(1) + comps_dom(end))*0.5;
%             x_pos_label = -4;
%             text(x_pos_label, y_pos_label, domain_names{dom}, 'Color', 'k', 'FontSize', 16, 'HorizontalAlignment','center','rotation',15,'fontweight','bold');
%         end

    %% set title and save the fnc
        
        algo_name = algo_names{j};
        algo_title = algo_titles{j};
        title([algo_title ' ' condition_title],FontSize=16);
        txt = strcat(['results/' algo_name '/Postprocessed_figures_' algo_name '/' condition '_correlation_matrix']);
        saveas(gcf,txt,'png')
    end
end