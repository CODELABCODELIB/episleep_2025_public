function makeCsvSleepFractureFraction(healthy, epilepsy, outputpath)
% Preallocate cell arrays for table variables
ID = [];
epilepsyID = [];
sleepFractureFraction = [];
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
    sleepFractureFraction = [sleepFractureFraction; healthy(i).sleepFractureFraction(:)];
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
    sleepFractureFraction = [sleepFractureFraction; epilepsy(i).sleepFractureFraction(:)];
    epilepsyCol = [epilepsyCol; ones(npoints, 1)];
    age = [age; epilepsy(i).Age'];
    sex = [sex; repmat(epilepsy(i).Gender, npoints, 1)];
    daylightHours = [daylightHours; epilepsy(i).daylightHours'];
    daylightSavingStart = [daylightSavingStart; epilepsy(i).daylightSavingOnsetWithin1Week'];
    daylightSavingStop = [daylightSavingStop; epilepsy(i).daylightSavingReversalWithin1Week'];
end

% Convert to table
output = table(ID, epilepsyID, sleepFractureFraction, epilepsyCol, age, sex, daylightHours, daylightSavingStart, daylightSavingStop, ...
               'VariableNames', {'ID', 'epilepsyID', 'sleepFractureFraction', 'epilepsy', 'age', 'sex', 'daylightHours', 'daylightSavingStart', 'daylightSavingStop'});

% Save table to CSV
writetable(output, fullfile(outputpath,'sleepFractureFraction.csv'));

end