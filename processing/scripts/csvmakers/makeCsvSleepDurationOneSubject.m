function makeCsvSleepDurationOneSubject(seinID, epilepsy, outputpath)

index = find([epilepsy.seinID] == seinID);

% Preallocate cell arrays for table variables
ID = [];
dayBeforeSleep = [];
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

% Process epilepsy individuals
for i = index
    npoints = length(epilepsy(i).sleepInfo.sleepDuration);
    
    ID = [ID; repmat(epilepsy(i).seinID, npoints, 1)];
    dayBeforeSleep = [dayBeforeSleep; epilepsy(i).sleepInfo.dayBeforeSleep(:)];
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
output = table(ID, dayBeforeSleep, sleepDuration, sleepStartTime, sleepStopTime, midSleepTime, epilepsyCol, age, sex, daylightHours, daylightSavingStart, daylightSavingStop, ...
               'VariableNames', {'ID', 'dayBeforeSleep', 'sleepDuration', 'sleepStartTime', 'sleepStopTime', 'midSleepTime', 'epilepsy', 'age', 'sex', 'daylightHours', 'daylightSavingStart', 'daylightSavingStop'});

% Save table to CSV
writetable(output, fullfile(outputpath,['sleepDurationOneSubject_' sprintf('%03d', seinID) '.csv']));

end