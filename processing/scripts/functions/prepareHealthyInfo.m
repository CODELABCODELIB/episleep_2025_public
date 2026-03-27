function healthyInfo = prepareHealthyInfo(healthysleepdata)
% PREPAREHEALTHYINFO Prepares a demographic table for healthy controls.
% 
% This function extracts and formats demographic data (ID, Date of Birth, 
% and Gender) from the provided `healthysleepdata`, then aligns sleep onset 
% and wake times for each healthy control.
%
% Syntax:
%   healthyInfo = prepareHealthyInfo(healthysleepdata)
%
% Inputs:
%   healthysleepdata - Structure containing demographic and sleep data for healthy controls.
%
% Outputs:
%   healthyInfo - Structure array with demographic info and aligned sleep data.

ID = [1:length(healthysleepdata.Demoinfo.PsyID)]';
DoB = healthysleepdata.Demoinfo.DoB';
DoB = datetime(DoB, 'TimeZone', 'GMT', 'Format', 'eee, dd MMM yyyy HH:mm:ss z');
Gender = healthysleepdata.Demoinfo.gender';
Gender(Gender > 2) = nan;
Gender = Gender - 1; % 0 = male, 1 = female
QAID = healthysleepdata.Demoinfo.pIDAll;

healthyInfo = struct('ID', {}, 'DoB' , {}, 'Gender', {}, 'QAID', {});
for i = 1:length(ID)
    healthyInfo(i).ID = ID(i);
    healthyInfo(i).DoB = DoB(i);
    healthyInfo(i).Gender = Gender(i);
    healthyInfo(i).QAID = QAID(i);
end

% Align sleep onset and wake times to sleep durations
for i = 1:length(healthyInfo)
%     sleepInfoPerTappID = cell(length(epilepsyInfo(i).tappIDs), 1);
%     sleepInfo = struct('sleepDuration', [], 'dayBeforeSleep', [], 'sleepTime', [], 'wakeTime', []);
    sleepInfo = alignSleepTimes(healthysleepdata, healthyInfo(i).ID(1));
    
    healthyInfo(i).sleepInfo = sleepInfo;
end

% Check if 90 or more days of data (doesnt check for nans)
for i = 1:length(healthyInfo)
    if isempty(fieldnames(healthyInfo(i).sleepInfo))
        healthyInfo(i).SufficientData = 0;
    elseif length(healthyInfo(i).sleepInfo.dayBeforeSleep) >= 90
        healthyInfo(i).SufficientData = 1;
    else
        healthyInfo(i).SufficientData = 0;
    end
end

% Remove <90 days and nan gender
healthyInfo = healthyInfo(logical([healthyInfo.SufficientData]));
healthyInfo = healthyInfo(~isnan([healthyInfo.Gender]));

end

