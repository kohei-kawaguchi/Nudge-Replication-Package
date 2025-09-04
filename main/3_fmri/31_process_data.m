%% Process Chikazoe's data into econ stlye
clear

path_input = '../../input/fmri';
path_clean = '../../cleaned/fmri';
time_length = 40;

%% process Nudge_trial_type
nayose = readmatrix(fullfile(path_input, 'Nudge_trial_type.xlsx'),'DataRange', 'B2:F11');

% plain 1, default 2, ease 3, endowment 4, endorsement 5
% now, row 1 and 6 represent plain, and row 2 and 7 represent default
defaul_type = rem(nayose - 1, 4);
modality_type = (nayose - 1 - defaul_type) ./ 4 + 1;

defaul_type = defaul_type + 1;
defaul_type([2:5, 7:end], :) = defaul_type([2:5, 7:end], :) + 1;

nayose_styled = (modality_type - 1) .* 5 + defaul_type;

%% process TC_4d
% unzip
if exist(fullfile(path_input, 'log_analyzed'), 'file') == 0
    unzip(fullfile(path_input, 'log_analyzed.zip'), path_input);
end
% unzip
if exist(fullfile(path_input, 'TCRESULT'), 'file') == 0
    unzip(fullfile(path_input, 'TCRESULT.zip'), path_input);
end


% list all the individulas from the file names
dir_info = dir(fullfile(path_input, 'TCRESULT'));
id_list = {dir_info.name};
id_extreme = {'VB2024030101FK'};
id_list = id_list(~ismember(id_list, id_extreme));

df_time_course = table();
for id = id_list
    % id
    file_name_id = fullfile(path_input, 'TCRESULT', char(id), 'TC_4d.mat');
    if exist(file_name_id, 'file') == 2
        struct_id = load(file_name_id);
        df_id = struct_id.TC1_4d;

        v_shuffle = readmatrix( fullfile(path_input, 'log_analyzed', append(char(id), 'StiminExp_InOrder.txt') )); % reshape(, [], 1)
        v_shuffle = v_shuffle(:,4);

        for run = 1:5
            for trial = 1:10
                trial_id = v_shuffle(10*(run-1)+trial);
                df_id_run_trial = array2table(df_id(:,:,run, trial), 'VariableNames', {'bias', 'ease','endowment','endorsement'});
                df_id_run_trial.run = repmat(run, time_length, 1);
                df_id_run_trial.trial = repmat(trial, time_length, 1);
                df_id_run_trial.time = (1:time_length)'; 
                df_id_run_trial.id = repmat(char(id), time_length, 1);

                q_type = nayose_styled(trial_id, run);
                treatment = rem(q_type - 1, 5);
                q_class = (q_type - (treatment+1)) / 5 ;
                df_id_run_trial.q_type = repmat(q_type, time_length, 1);
                df_id_run_trial.treatment = repmat(treatment, time_length, 1);
                df_id_run_trial.q_class = repmat(q_class, time_length, 1);
                
                % save
                df_time_course = [df_time_course; df_id_run_trial];
            end
        end
    else
        display(strcat('This id is missing: ', char(id)))
    end
end
if ~exist(path_clean, 'dir')
    mkdir(path_clean);
end
writetable(df_time_course, fullfile(path_clean, 'df_time_course.csv'))


%% process RespinExp_InOrder.txt
% list all the individulas from the file names
dir_info = dir(fullfile(path_input, 'log_analyzed'));
file_name_id_list = {dir_info(startsWith({dir_info.name}, 'V') & endsWith({dir_info.name}, 'RespinExp_InOrder.txt')).name};
id_list = erase(file_name_id_list, 'RespinExp_InOrder.txt');

v_nayose = reshape(nayose_styled, [], 1);
df_answer = table();
for i = 1:length(id_list)
    id = id_list(i);
    v_answer = reshape(readmatrix( fullfile(path_input, 'log_analyzed', char(file_name_id_list(i))) ), [], 1);
    v_run = reshape(repmat(1:5, 10, 1), [], 1);

    v_shuffle = readmatrix( fullfile(path_input, 'log_analyzed', append(char(id), 'StiminExp_InOrder.txt') )); % reshape(, [], 1)
    v_shuffle = v_shuffle(:,4);

    df_answer_id_temp = table(v_nayose, v_answer, v_run, 'VariableNames', {'q_type', 'ans', 'run'});
    df_answer_id = table();
    % reorder the df by each run
    for run = 1:5
        df_answer_id_run = df_answer_id_temp(df_answer_id_temp.run == run, :);
        df_answer_id_run_sorted = df_answer_id_run(v_shuffle((10*(run-1)+1):(10*run)), :);
        df_answer_id_run_sorted.trial = (1:10)';
        df_answer_id = [df_answer_id; df_answer_id_run_sorted];
    end
    df_answer_id = sortrows(df_answer_id, 'q_type');
    df_answer_id.id = repmat(char(id), length(v_answer), 1);
    df_answer_id.treatment = rem(df_answer_id.q_type - 1, 5);
    df_answer_id.q_class = (df_answer_id.q_type - (df_answer_id.treatment+1)) / 5 ;
     
    % save 
    df_answer = [df_answer; df_answer_id];
end
writetable(df_answer, fullfile(path_clean, 'df_answer.csv'))