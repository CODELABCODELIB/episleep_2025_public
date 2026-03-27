function makeCsvShortSleepFrequency(healthy, epilepsy, outputpath)
% Preallocate cell arrays for table variables
ID = [];
shortSleepFrequency = [];
epilepsyCol = [];
age = [];
sex = [];
daylightHours = [];
daylightSavingStart = [];
daylightSavingStop = [];

% Process healthy individuals
for i = 1:length(healthy)
    data = healthy(i).shortSleepFrequency;

    npoints = length(data.frequencies);
    
    ID = [ID; repmat(i, npoints, 1)];
    shortSleepFrequency = [shortSleepFrequency; data.frequencies'];
    epilepsyCol = [epilepsyCol; zeros(npoints, 1)];
    age = [age; data.age'];
    sex = [sex; repmat(healthy(i).Gender, npoints, 1)];
    daylightHours = [daylightHours; data.daylighthours'];
    daylightSavingStart = [daylightSavingStart; data.daylightsavingstart'];
    daylightSavingStop = [daylightSavingStop; data.daylightsavingstop'];
end

lastID = length(healthy);

% Process epilepsy individuals
for i = 1:length(epilepsy)
    data = epilepsy(i).shortSleepFrequency;

    npoints = length(data.frequencies);
    
    ID = [ID; repmat(lastID + i, npoints, 1)];
    shortSleepFrequency = [shortSleepFrequency; data.frequencies'];
    epilepsyCol = [epilepsyCol; ones(npoints, 1)];
    age = [age; data.age'];
    sex = [sex; repmat(epilepsy(i).Gender, npoints, 1)];
    daylightHours = [daylightHours; data.daylighthours'];
    daylightSavingStart = [daylightSavingStart; data.daylightsavingstart'];
    daylightSavingStop = [daylightSavingStop; data.daylightsavingstop'];
end

% Convert to table
output = table(ID, shortSleepFrequency, epilepsyCol, age, sex, daylightHours, daylightSavingStart, daylightSavingStop, ...
               'VariableNames', {'ID', 'shortSleepFrequency', 'epilepsy', 'age', 'sex', 'daylightHours', 'daylightSavingStart', 'daylightSavingStop'});

% Save table to CSV
writetable(output, fullfile(outputpath,'shortSleepFrequency.csv'));

end