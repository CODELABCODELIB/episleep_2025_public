function makeCsvCumulativeSleepDebt(healthy, epilepsy, outputpath)
% Preallocate cell arrays for table variables
ID = [];
cumulativeSleepDebt = [];
epilepsyCol = [];
age = [];
sex = [];
daylightHours = [];
daylightSavingStart = [];
daylightSavingStop = [];

% Process healthy individuals
for i = 1:length(healthy)
    data = healthy(i).cumulativeSleepDebt;

    npoints = length(data.debt);
    
    ID = [ID; repmat(i, npoints, 1)];
    cumulativeSleepDebt = [cumulativeSleepDebt; data.debt'];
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
    data = epilepsy(i).cumulativeSleepDebt;

    npoints = length(data.debt);
    
    ID = [ID; repmat(lastID + i, npoints, 1)];
    cumulativeSleepDebt = [cumulativeSleepDebt; data.debt'];
    epilepsyCol = [epilepsyCol; ones(npoints, 1)];
    age = [age; data.age'];
    sex = [sex; repmat(epilepsy(i).Gender, npoints, 1)];
    daylightHours = [daylightHours; data.daylighthours'];
    daylightSavingStart = [daylightSavingStart; data.daylightsavingstart'];
    daylightSavingStop = [daylightSavingStop; data.daylightsavingstop'];
end

% Convert to table
output = table(ID, cumulativeSleepDebt, epilepsyCol, age, sex, daylightHours, daylightSavingStart, daylightSavingStop, ...
               'VariableNames', {'ID', 'cumulativeSleepDebt', 'epilepsy', 'age', 'sex', 'daylightHours', 'daylightSavingStart', 'daylightSavingStop'});

% Save table to CSV
writetable(output, fullfile(outputpath,'cumulativeSleepDebt.csv'));


%% Make table with cumulative sleep debt per day
% Preallocate cell arrays for table variables
ID = [];
cumulativeSleepDebtPerDay = [];
epilepsyCol = [];

% Process healthy individuals
for i = 1:length(healthy)
    data = healthy(i).cumulativeSleepDebt;

    npoints = size(data.debtsPerDay,1);
    
    ID = [ID; repmat(i, npoints, 1)];
    cumulativeSleepDebtPerDay = [cumulativeSleepDebtPerDay; data.debtsPerDay];
    epilepsyCol = [epilepsyCol; zeros(npoints, 1)];
end

lastID = length(healthy);

% Process epilepsy individuals
for i = 1:length(epilepsy)
    data = epilepsy(i).cumulativeSleepDebt;

    npoints = size(data.debtsPerDay,1);
    
    ID = [ID; repmat(i, npoints, 1)];
    cumulativeSleepDebtPerDay = [cumulativeSleepDebtPerDay; data.debtsPerDay];
    epilepsyCol = [epilepsyCol; ones(npoints, 1)];
end

% Convert to table
output = table(ID, epilepsyCol, cumulativeSleepDebtPerDay, ...
               'VariableNames', {'ID', 'epilepsy', 'cumulativeSleepDebtPerDay'});

% Save table to CSV
writetable(output, fullfile(outputpath,'cumulativeSleepDebtPerDay.csv'));

end