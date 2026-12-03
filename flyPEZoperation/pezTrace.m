function pezTrace(msg,logDir)
% pezTrace  TEMPORARY freeze diagnostic. Appends one timestamped line to
% pezFreezeTrace.log and closes the file, so the last line on disk is the
% last step reached before a freeze.
%   pezTrace('init',dirPath)  sets the log folder (call once at startup).
%   pezTrace('text')          writes a line.
% The file is opened, appended and closed for every line on purpose: a hard
% freeze must not lose buffered lines.
% The call chain (dbstack) is added to every line except the periodic
% 'tPlay alive' heartbeat, which has no useful call chain.
% To remove: delete this file and every line that starts with pezTrace(.
persistent logPath consolePath writeCount
maxBytes = 20e6;  % keep each file under about this size
checkEvery = 500; % lines between size checks
try
    if nargin > 1
        if ~isfolder(logDir), mkdir(logDir), end
        logPath = fullfile(logDir,'pezFreezeTrace.log');
        consolePath = fullfile(logDir,'pezConsole.log');
        writeCount = 0;
        rotateIfLarge(logPath,maxBytes);
        rotateIfLarge(consolePath,maxBytes);
        diary(consolePath) % saves Command Window text
        diary on
    end
    if isempty(logPath), return, end
    writeCount = writeCount+1;
    if mod(writeCount,checkEvery) == 0
        rotateIfLarge(logPath,maxBytes);
        % The diary file stays open, so close it around the rotation.
        if rotateIfLarge(consolePath,maxBytes,true)
            diary(consolePath)
            diary on
        end
    end
    fid = fopen(logPath,'a');
    if fid < 0, return, end
    c = clock;
    stamp = sprintf('%04d-%02d-%02d %02d:%02d:%02d.%03d',c(1),c(2),c(3),c(4),c(5),...
        floor(c(6)),floor(mod(c(6),1)*1000)); % yyyy-mm-dd HH:MM:SS.FFF
    if strncmp(msg,'tPlay alive',11)
        chainText = '';
    else
        st = dbstack;
        names = strrep({st.name},'runPezControl_v16_3/','');
        chainText = ['    [' strjoin(names(2:min(end,8)),' < ') ']'];
    end
    fprintf(fid,'%s  %s  %s%s\r\n',stamp,getenv('COMPUTERNAME'),msg,chainText);
    fclose(fid);
catch
end
end

function didRotate = rotateIfLarge(filePath,maxBytes,diaryIsOpen)
% Renames filePath to filePath.old when it is larger than maxBytes.
% diaryIsOpen: turn the diary off first so the file can be moved.
didRotate = false;
fileInfo = dir(filePath);
if ~isempty(fileInfo) && fileInfo.bytes > maxBytes
    if nargin > 2 && diaryIsOpen, diary off, end
    try
        movefile(filePath,[filePath '.old'],'f')
        didRotate = true;
    catch
        if nargin > 2 && diaryIsOpen, diary on, end % keep logging if the move failed
    end
end
end
