function ntbl = addpartinfo(xlsxpath, tblpath)
% ADDPARTINFO Adds participant information to the tappigraphy metadata table.
%
%   ntbl = ADDPARTINFO(xlsxpath, tblpath) merges participant demographics
%   and study metadata from an Excel file into an existing tappigraphy
%   metadata table stored in a .mat file.
%
%   Inputs:
%       xlsxpath - Path to the Excel file (.xlsx) containing participant
%                  information, with columns: QAID, YOB, MOB, Gender,
%                  StartDate, StopDate, ID, StopReason, isInclusion.
%       tblpath  - Path to the .mat file containing the tappigraphy
%                  metadata table (variable 'tbl').
%
%   Output:
%       ntbl - Updated table with added columns: DOB, gender, start, stop,
%              seinID, stopReason, isInclusion, and tappID. Participants
%              are matched on the QAID field.

% Load participant information
participantinfo = readtable(xlsxpath); 

% Load tappigraphy metadata table
tapmetadata = load(tblpath);

% Initialize new columns
newCol = NaT(height(tapmetadata.tbl), 1, 'TimeZone', 'GMT');
tapmetadata.tbl.("DOB") = newCol;
newCol = NaN(height(tapmetadata.tbl), 1);
tapmetadata.tbl.("gender") = newCol;
newCol = NaT(height(tapmetadata.tbl), 1);
tapmetadata.tbl.("start") = newCol;
newCol = NaT(height(tapmetadata.tbl), 1);
tapmetadata.tbl.("stop") = newCol;
newCol = NaN(height(tapmetadata.tbl), 1);
tapmetadata.tbl.("seinID") = newCol;
newCol = cell(height(tapmetadata.tbl), 1);
tapmetadata.tbl.("stopReason") = newCol;
newCol = NaN(height(tapmetadata.tbl), 1);
tapmetadata.tbl.("isInclusion") = newCol;

% Fill new columns
for i = 1:height(participantinfo)
    
    % Check if participant is in Quantactions table
    try
        iData = find(strcmp(tapmetadata.tbl.QAID, participantinfo.QAID{i}));
    catch
        disp([participantinfo.QAID{i}, ' not found'])
        continue
    end

    % Add date of birth to table
    dateOfBirth = datetime(participantinfo.YOB(i), participantinfo.MOB(i), 1, 'TimeZone', 'GMT', 'Format', 'eee, dd MMM yyyy HH:mm:ss z');
    tapmetadata.tbl.DOB(iData) = dateOfBirth;

    % Add gender to table
    tapmetadata.tbl.gender(iData) = participantinfo.Gender(i);

    % Add start and stop date to table
    tapmetadata.tbl.start(iData) = participantinfo.StartDate(i);
    tapmetadata.tbl.stop(iData) = participantinfo.StopDate(i);

    % Add partpicipation ID to table
    tapmetadata.tbl.seinID(iData) = participantinfo.ID(i);

    % Add stop reason to table
    tapmetadata.tbl.stopReason(iData) = participantinfo.StopReason(i);
    tapmetadata.tbl.isInclusion(iData) = participantinfo.isInclusion(i);
end

ntbl = tapmetadata.tbl;
ntbl.tappID = [1:height(ntbl)]';

end