function makeCsvSleepDuration(healthy, epilepsy, outputpath)
% Preallocate cell arrays for table variables
ID = [];
epilepsyID = [];
healthyID = [];
sleepDuration = [];
sleepStartTime = [];
sleepStopTime = [];
midSleepTime = [];
epilepsyCol = [];
age = [];
sex = [];
daylightHours = [];
daylightSavingStart = [];
daylightSavingStop = [];

% Process healthy individuals
for i = 1:length(healthy)
    npoints = length(healthy(i).sleepInfo.sleepDuration);
    
    ID = [ID; repmat(i, npoints, 1)];
    epilepsyID = [epilepsyID; NaN(npoints, 1)];
    healthyID = [healthyID; repmat(healthy(i).ID, npoints, 1)];
    sleepDuration = [sleepDuration; healthy(i).sleepInfo.sleepDuration(:)];
    sleepStartTime = [sleepStartTime; healthy(i).sleepInfo.sleepTime(:)];
    sleepStopTime = [sleepStopTime; healthy(i).sleepInfo.sleepTime(:) + healthy(i).sleepInfo.sleepDuration(:)*60*60*1000];
    midSleepTime = [midSleepTime; healthy(i).midSleepTime(:)];
    epilepsyCol = [epilepsyCol; zeros(npoints, 1)];
    age = [age; healthy(i).Age'];
    sex = [sex; repmat(healthy(i).Gender, npoints, 1)];
    daylightHours = [daylightHours; healthy(i).daylightHours'];
    daylightSavingStart = [daylightSavingStart; healthy(i).daylightSavingOnsetWithin1Week'];
    daylightSavingStop = [daylightSavingStop; healthy(i).daylightSavingReversalWithin1Week'];
end

lastID = length(healthy);

% Process epilepsy individuals
for i = 1:length(epilepsy)
    npoints = length(epilepsy(i).sleepInfo.sleepDuration);
    
    ID = [ID; repmat(lastID+i, npoints, 1)];
    epilepsyID = [epilepsyID; repmat(epilepsy(i).seinID, npoints, 1)];
    healthyID = [healthyID; NaN(npoints, 1)];
    sleepDuration = [sleepDuration; epilepsy(i).sleepInfo.sleepDuration(:)];
    sleepStartTime = [sleepStartTime; epilepsy(i).sleepInfo.sleepTime(:)];
    sleepStopTime = [sleepStopTime; epilepsy(i).sleepInfo.sleepTime(:) + epilepsy(i).sleepInfo.sleepDuration(:)*60*60*1000];
    midSleepTime = [midSleepTime; epilepsy(i).midSleepTime(:)];
    epilepsyCol = [epilepsyCol; ones(npoints, 1)];
    age = [age; epilepsy(i).Age'];
    sex = [sex; repmat(epilepsy(i).Gender, npoints, 1)];
    daylightHours = [daylightHours; epilepsy(i).daylightHours'];
    daylightSavingStart = [daylightSavingStart; epilepsy(i).daylightSavingOnsetWithin1Week'];
    daylightSavingStop = [daylightSavingStop; epilepsy(i).daylightSavingReversalWithin1Week'];
end

% Convert to table
output = table(ID, epilepsyID, healthyID, sleepDuration, sleepStartTime, sleepStopTime, midSleepTime, epilepsyCol, age, sex, daylightHours, daylightSavingStart, daylightSavingStop, ...
               'VariableNames', {'ID', 'epilepsyID', 'healthyID', 'sleepDuration', 'sleepStartTime', 'sleepStopTime', 'midSleepTime', 'epilepsy', 'age', 'sex', 'daylightHours', 'daylightSavingStart', 'daylightSavingStop'});

% Save table to CSV
writetable(output, fullfile(outputpath,'sleepDuration.csv'));

end