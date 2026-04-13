clear
close all

tStart = tic;
algo_names = {'RGCA','regIVA','tf_cIVAG','ar_cIVAG'};
algo_titles = {'RGCA','regIVA','tf-cIVA-G','ar-cIVA-G'};
J = length(algo_names);

load('results\pca_reduced_data\june_ica_parameter_info.mat')
load('resources/sub_info_BSNIP_allPR.mat')
mask_ind = sesInfo.mask_ind;
load("results/pca_reduced_data/BSNIP_groups.mat","groups");
clear sesInfo

ref_signals = icatb_read_data('resources/Neuromark_fMRI_1.0.nii',[],mask_ind);
ref_signals = ref_signals';
ref_signals = normalize(ref_signals, 2);

N = 85;
[P,T] = size(ref_signals); %# of references, # of samples
K = 98;

%% define the colors and domains

c =  [0.25, 0.30, 0.79;...
      0.45, 0.80, 0.69;...
      0.98, 0.40, 0.35;...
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
domain_names = {'SC','AU','SM','VI','CC','DMN','CB','Free components'};

for j = 1:J
    algo_name = algo_names{j};
    algo_title = algo_titles{j};
    clear x_positions y_positions x y
    N = 85;
    if ismember(algo_name,{'RGCA','regIVA'})
        N = 53;
    end

    %% compute statistics of the correlations

    load(['results/' algo_name '/M_free.mat'],"M_free");
    M_free = abs(M_free);
    M_sz_free = M_free(1:N,:,groups==1);
    M_hc_free = M_free(1:N,:,groups==0);
    idx = 1:N;
    max_corr = 1:N;
    x = 1:N;
    y = 1:N;
    for i = 1:N
        [max_corr(i),idx(i)] = max(mean(M_free(i,:,:),3));
        x(i) = mean(M_hc_free(i,idx(i),:));
        y(i) = mean(M_sz_free(i,idx(i),:)); 
    end
%% Display bars
    all_data = [max_corr(:), x(:), y(:)];
    max_data = max(all_data');
    figure;
    h = bar(all_data,'grouped');

    for k = 1:numel(h)
        h(k).FaceColor = c(k,:); 
    end
    ylim([0 1]);   % laisse un peu de place au-dessus des barres
    title(algo_title);
%             xlabel('Components');
    ylabel('Mean correlation with corresponding reference');
    legend({'All subjects','HC','SZ'}, 'Location','best');

%% Add numbers above each bar
    for n = 1:N
        text(n, max_data(n) + 0.02, num2str(idx(n)), ...   % bar number
             'HorizontalAlignment', 'center', ...
             'FontSize', 8, 'Color', 'k');
    end
 %% Name of domain 
    D = length(domains) - ismember(algo_name,{'RGCA','regIVA'});

    for dom = 1:D
        comps_dom = domains{dom};
        x_pos = comps_dom(end)+0.5;
        xline(x_pos, '--', 'Color', 'k', 'LineWidth', 2, ...
       'HandleVisibility', 'off');
        x_pos_label = (comps_dom(1) + comps_dom(end))*0.5;
        y_pos_label = -0.1;
        text(x_pos_label, y_pos_label, domain_names{dom}, 'Color', 'k', 'FontSize', 16, 'HorizontalAlignment','center');
    end
%% Saving the figure
    txt = strcat(['results/' algo_name '/Postprocessed_figures_' algo_name '/Barplots_Mean_correlations']);
    saveas(gcf,txt,'eps')
end