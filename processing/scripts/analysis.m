% define paths
gitdatapath = '/home/arthur/episleep_2024/data';
linuxdatapath = '/mnt/BETA1T/Arthur';
cachePath = fullfile(gitdatapath, 'cache');
addpath("functions")
addpath("helpers")
addpath("csvmakers")

% check if cache exists
cacheFileHealthy = fullfile(cachePath, 'healthyInfoii.mat');
cacheFileEpilepsy = fullfile(cachePath, 'epilepsyInfoii.mat');

if exist(cacheFileHealthy, 'file') && exist(cacheFileEpilepsy, 'file')
    % Load data from cache if available
    disp('Loading data from cache...');

    load(cacheFileHealthy);
    load(cacheFileEpilepsy);
else
    % Load data if cache is not available
    disp('Cache not found. Processing data...');

    % Load healthysleepdata and episleepdata from files
    healthysleepdata = load(fullfile(linuxdatapath, 'TapFracture', 'Complied_sleep_times_tapCounts_April2025.mat'));
    episleepdata = load(fullfile(linuxdatapath, 'TapFracture', 'Complied_sleep_times_tapCounts_April2025_Epi.mat'));

    % make healthy control table with demographics
    healthyInfo = prepareHealthyInfo(healthysleepdata);

    % make epilepsy table with demographics
    epilepsyInfo = prepareEpilepsyInfo(gitdatapath, episleepdata);

    clear healthysleepdata episleepdata

    % calculate tap counts per week
    healthyInfo = checkTapCount(healthyInfo);
    epilepsyInfo = checkTapCount(epilepsyInfo);
    
    % exclude long nights
    healthyInfo = removeLongNights(healthyInfo);
    epilepsyInfo = removeLongNights(epilepsyInfo);

    % count successful estimations
    countsHealthy = checkSleepEstimationSucces(healthyInfo);
    countsEpilepsy = checkSleepEstimationSucces(epilepsyInfo);

    % add daylight saving info
    healthyInfo = addDaylightSaving(healthyInfo);
    epilepsyInfo = addDaylightSaving(epilepsyInfo);

    % add daylight hours
    healthyInfo = addDaylightHours(healthyInfo);
    epilepsyInfo = addDaylightHours(epilepsyInfo);

    % Save the processed data to cache
    if ~exist(cachePath, 'dir')
        mkdir(cachePath);  % Create the cache folder if it doesn't exist
    end
    save(cacheFileHealthy, 'healthyInfo');
    save(cacheFileEpilepsy, 'epilepsyInfo');

    clear linuxdatapath
end

% to clean the outputs, from now on only work with ids with identifiable
% sleep
seinidsnotcontributing = [1, 3, 27, 45, 89, 97];
logicalnotcontributing = ismember([epilepsyInfo(:).seinID]', seinidsnotcontributing);
epilepsyInfo(logicalnotcontributing) = [];

healthyidscontributing = load(fullfile(cachePath, "contributingidshealthy.mat"));
healthyidscontributing = healthyidscontributing.contributingidshealthy;
logicalcontributing = ismember([healthyInfo(:).ID]', healthyidscontributing);
healthyInfo(~logicalcontributing) = [];

% add age per day
healthyInfo = addAge(healthyInfo);
epilepsyInfo = addAge(epilepsyInfo);

% add baseline age
for i = 1:length(healthyInfo)
    ages = healthyInfo(i).Age;
    healthyInfo(i).AgeBeginning = ages(1);
end
% median([healthyInfo(:).AgeBeginning])
% prctile([healthyInfo(:).AgeBeginning],25)
% prctile([healthyInfo(:).AgeBeginning],75)

for i = 1:length(epilepsyInfo)
    ages = healthyInfo(i).Age;
    epilepsyInfo(i).AgeBeginning = ages(1);
end
% median([epilepsyInfo(:).AgeBeginning])
% prctile([epilepsyInfo(:).AgeBeginning],25)
% prctile([epilepsyInfo(:).AgeBeginning],75)

% calculate sleep debt
healthyInfo = getCumulativeSleepDebt(healthyInfo);
epilepsyInfo = getCumulativeSleepDebt(epilepsyInfo);

% calculate short sleep frequency
healthyInfo = getShortSleepFrequency(healthyInfo);
epilepsyInfo = getShortSleepFrequency(epilepsyInfo);

% calculate mid-sleep time
healthyInfo = addMidsleepTime(healthyInfo);
epilepsyInfo = addMidsleepTime(epilepsyInfo);

% calculate social jetlag
healthyInfo = getSocialJetlag(healthyInfo);
epilepsyInfo = getSocialJetlag(epilepsyInfo);

% calculate average and variability of mid-sleep time
healthyInfo = getMidSleepStatistics(healthyInfo);
epilepsyInfo = getMidSleepStatistics(epilepsyInfo);

% sleep fractire
healthyInfo = getSleepFracture(healthyInfo);
epilepsyInfo = getSleepFracture(epilepsyInfo);

% make csv files for further analysis
makeCsvSleepDuration(healthyInfo,epilepsyInfo,fullfile(gitdatapath, 'results'))
makeCsvMidSleepTime(healthyInfo,epilepsyInfo,fullfile(gitdatapath, 'results'))
makeCsvSocialJetlag(healthyInfo,epilepsyInfo,fullfile(gitdatapath, 'results'))
makeCsvCumulativeSleepDebt(healthyInfo,epilepsyInfo,fullfile(gitdatapath, 'results'))
makeCsvShortSleepFrequency(healthyInfo,epilepsyInfo,fullfile(gitdatapath, 'results'))
makeCsvSleepFractureFraction(healthyInfo,epilepsyInfo,fullfile(gitdatapath, 'results'))

% optionally: export individual sleep durations for plotting purposes
makeCsvSleepDurationOneSubject(49,epilepsyInfo,fullfile(gitdatapath, 'results'))

