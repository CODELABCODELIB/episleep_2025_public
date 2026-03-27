function epilepsyInfo = prepareEpilepsyInfo(gitdatapath, episleepdata)
% PREPAREEPILEPSYINFO Prepares a demographic table for epilepsy subjects.
% 
% This function extracts and formats demographic data (seinID, DoB, Gender) 
% from an Excel file and a MAT file. It also aligns sleep data with 
% participant-specific start and stop dates, and trims the data based on 
% those dates.
%
% Syntax:
%   epilepsyInfo = prepareEpilepsyInfo(gitdatapath, episleepdata)
%
% Inputs:
%   gitdatapath - Path to the directory containing the required files.
%   episleepdata - Structure containing epilepsy-specific sleep data.
%
% Outputs:
%   epilepsyInfo - Structure array with demographic info and aligned sleep data.

xlsxpath = fullfile(gitdatapath, 'ParticipantInfo20250324.xlsx');
tblpath = fullfile(gitdatapath, 'tbl.mat'); 

% combine info from the Excel and MAT files
tbl = addpartinfo(xlsxpath, tblpath);

epilepsyInfo = struct('seinID', {}, 'DoB', {}, 'Gender', {}, 'tappIDs', {}, 'startDate', {}, 'stopDate', {}, 'QAID', {});

for i = 1:200
    tblSubject = tbl(tbl.seinID == i, :);
    
    if ~isempty(tblSubject)
        epilepsyInfo(end+1).seinID = i;
        epilepsyInfo(end).DoB = tblSubject.DOB(1);
        epilepsyInfo(end).Gender = tblSubject.gender(1);
        epilepsyInfo(end).tappIDs = tblSubject.tappID;
        epilepsyInfo(end).startDate = posixtime(tblSubject.start(1))*1000;
        epilepsyInfo(end).stopDate = posixtime(tblSubject.stop(1))*1000;
        epilepsyInfo(end).stopReason = tblSubject.stopReason(1);
        epilepsyInfo(end).isInclusion = tblSubject.isInclusion(1);
        epilepsyInfo(end).QAID = tblSubject.QAID(1);
    end
end

% Align sleep onset and wake times to sleep durations
for i = 1:length(epilepsyInfo)
    sleepInfo = alignSleepTimes(episleepdata, epilepsyInfo(i).tappIDs(1));  
    epilepsyInfo(i).sleepInfoUntrimmed = sleepInfo;
end

% Trim sleep data based on official start and stop dates
for i = 1:length(epilepsyInfo)
    if ~isempty(fieldnames(epilepsyInfo(i).sleepInfoUntrimmed))
        idxKeep = (epilepsyInfo(i).sleepInfoUntrimmed.dayBeforeSleep > epilepsyInfo(i).startDate) & (epilepsyInfo(i).sleepInfoUntrimmed.dayBeforeSleep < epilepsyInfo(i).stopDate);
        
        trimmed = epilepsyInfo(i).sleepInfoUntrimmed;  % copy
        fields = fieldnames(trimmed);
        for j = 1:numel(fields)
            trimmed.(fields{j}) = trimmed.(fields{j})(idxKeep); 
        end
        epilepsyInfo(i).sleepInfo = trimmed;
    
        clear idxKeep trimmed fields
    else
        epilepsyInfo(i).sleepInfo = struct();
    end
end

% Check if 90 or more days of data (doesnt check for nans)
for i = 1:length(epilepsyInfo)
    if isempty(fieldnames(epilepsyInfo(i).sleepInfo))
        epilepsyInfo(i).SufficientData = 0;
    elseif length(epilepsyInfo(i).sleepInfo.dayBeforeSleep) >= 90-3  % little margin
        epilepsyInfo(i).SufficientData = 1;
    else
        epilepsyInfo(i).SufficientData = 0;
    end
end

epilepsyInfo = epilepsyInfo(logical([epilepsyInfo.SufficientData]));

end

