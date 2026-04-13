clear
close all

tStart = tic;
algo_names = {'RGCA','regIVA_G','ar_cIVAG','tf_cIVAG'};
algo_titles = {'RGCA','regIVA-G','ar-cIVA-G','tf-cIVA-G'};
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

for j = 1:J
    algo_name = algo_names{j};
    algo_title = algo_titles{j};
    N = 53;
%     if ismember(algo_name,{'RGCA','regIVA_G'})
%         N = 53;
%     end
    clear data_for_violin x_positions y_positions x y

    %% compute statistics of the correlations

    load(['results/' algo_name '/M_free.mat'],"M_free");
    M_free = abs(M_free);
    M_sz_free = M_free(1:N,:,groups==1);
    M_hc_free = M_free(1:N,:,groups==0);
    idx = 1:N;
    x = squeeze(zeros(size(M_hc_free(:,1,:))));
    y = squeeze(zeros(size(M_sz_free(:,1,:))));
    for i = 1:N
        [~,idx(i)] = max(mean(M_free(i,:,:),3));
        x(i,:) = M_hc_free(i,idx(i),:);
        y(i,:) = M_sz_free(i,idx(i),:);
        [m(i),~,~,~] = ttest2(x(i,:),y(i,:));
        [h(i),~,~] = kstest2(x(i,:),y(i,:));
    end
    
    %% Prepare data for violin plot
    data_for_violin = [x';y'];
    group_labels = categorical(groups);
    
    %%  Generate violin plot
    fig = figure('WindowState', 'maximized');
    daviolinplot(data_for_violin,...
        'groups', group_labels,...
        'legend',{'HC','SZ'},...
        'violin','full',...
        'box',0,...
        'smoothing',0.015,...
        'xtlabels',1:N,...
        'colors',[c(1,:); c(2,:)],...
        'whiskers',1,...
        'outliers',0....
        );
    ax = gca;
    ax.XTick = 1:N;
    ax.XTickLabel = 1:N; 

    if j >= 2
        legend off      % retire la légende
    end
%     title(algo_title);
%     xlabel(algo_title);    
    set(gcf,'Position', [0 15 1600 200]);
    set(gca,'FontSize', 30)
    ylabel(algo_title,'FontSize',30);
    ax.XAxis.FontSize = 16;  
    if j <= 3
        set(gca, 'XTick', []);
    end
    axis([0 N+1 0.2 1]);
%     if j <= 2
%         axis([0 N+1 0.2 1]);
%     end
    %%  Numbers above violins
    x_positions = 1:N;
    y_positions = max(data_for_violin, [], 1) + 0.08; 
    
    for i = 1:N
        if m(i)==1
            text(x_positions(i), y_positions(i)+0.05, sprintf('*'), ...
            'HorizontalAlignment', 'center', 'FontSize', 22, 'Color', 'b');
        end
        if h(i)==1
            text(x_positions(i), y_positions(i), sprintf('*'), ...
            'HorizontalAlignment', 'center', 'FontSize', 22, 'Color', 'r');
        end
    end
%% Name of domain 
    D = length(domains);
    for dom = 1:D
        comps_dom = domains{dom};
        x_pos = comps_dom(end)+0.5;
        xline(x_pos, '--', 'Color', 'k', 'LineWidth', 2, ...
       'HandleVisibility', 'off');
        x_pos_label = (comps_dom(1) + comps_dom(end))*0.5;
        y_pos_label = 0.80;
        if j==1
            text(x_pos_label, y_pos_label, domain_names{dom}, 'Color', 'k', 'fontweight', 'bold', 'FontSize', 20, 'rotation', 30, 'HorizontalAlignment','center');
        end
    end
%% Saving the figure
    txt = strcat(['results/' algo_name '/Postprocessed_figures_' algo_name '/Violinplot_correlations' ]);
    saveas(gcf,txt,'png')
    saveas(gcf,txt,'fig')
end
