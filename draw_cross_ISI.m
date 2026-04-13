clear;

%% define the algorithms, conditions and mode to draw


algo_names = {'RGCA','regIVA','tf_cIVAG','ar_cIVAG'};
algo_titles = {'RGCA','regIVA','tf-cIVA-G','ar-cIVA-G'};
J = length(algo_names);
mode = 'partial'; % 'partial' or 'full'
Ws = {};

%% define dimensions

R = 53;
N = 85;

%% load the demixing matrices

for j = 1:J
    algo_name = algo_names{j};
    load(['results/' algo_name '/june_exp_W' ], 'W_eff')
    Ws{j} = W_eff;
    As{j} = zeros(size(W_eff));
    for k = 1:size(W_eff,3)
        As{j}(:,:,k) = inv(W_eff(:,:,k));
    end
end


%% prepare data for the cross ISI matrix

cross_joint_isi = zeros(J,J);
for j = 1:J
    for i = j+1:J
        if strcmpi(mode,'full')
            cross_joint_isi(j,i) = joint_isi(Ws{j},As{i},N);
        else
            cross_joint_isi(j,i) = joint_isi(Ws{j},As{i},R);
        end
        cross_joint_isi(i,j) = cross_joint_isi(j,i);
    end
end    


%% create and display the cross_isi matrix

figure;
imagesc(cross_joint_isi);            % affiche la matrice en couleur
colorbar;              % ajoute l'échelle de couleur
axis equal;            % rend les cases carrées
axis tight;            % ajuste les axes

[nrows, ncols] = size(cross_joint_isi);
for i = 1:nrows
    for j = 1:ncols
        if strcmpi(mode,'partial')
            text(j, i, sprintf('%.3f', cross_joint_isi(i,j)), ... % valeur avec 3 décimales
             'HorizontalAlignment', 'center','Color', 'w','FontWeight', 'bold','FontSize',16);
        else
            text(j, i, sprintf('%.2f', cross_joint_isi(i,j)), ... % valeur avec 2 décimales
             'HorizontalAlignment', 'center','Color', 'w','FontWeight', 'bold','FontSize',16);
        end
    end
end

% Titres des lignes et colonnes
set(gca, 'XTick', 1:4, 'XTickLabel', algo_titles);
set(gca, 'YTick', 1:4, 'YTickLabel', algo_titles);

% Options esthétiques

colormap(whitejet(128));
if strcmpi(mode,'full')
    clim([0 1]);
else
    clim([0 0.2]);
end

set(gcf,'color','w');        % palette de couleurs (tu peux tester 'parula', 'hot', etc.)
set(gca,'FontSize',12) % taille du texte

%% set title and save the fnc

if strcmpi(mode,'full')
%     title('Cross jISI',FontSize=16);
    txt = 'results/cross_joint_isi';
else 
%     title('Partial cross jISI',FontSize=16);
    txt = 'results/partial_cross_joint_isi';
end
saveas(gcf,txt,'png')
 



