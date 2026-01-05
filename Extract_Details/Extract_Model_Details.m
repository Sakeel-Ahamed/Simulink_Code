model = "fullCANModel";
file = "details.xlsx";

load_system(model);
blocks = find_system(model);
blocks = blocks(2:end);   % remove model itself
numBlocks = numel(blocks);

% Preallocate storage
blockNames = strings(numBlocks,1);
positions  = zeros(numBlocks,4);

types = strings(numBlocks, 1);
blockOrigName = strings(numBlocks, 1);

%strip details of the block inside the model 
for i=1:numBlocks
    blockNames(i) = blocks{i};
    positions(i, :) = get_param(blocks{i}, "Position");
    blockOrigName(i) = get_param(blocks{i}, "BlockType");

    blockType = get_param(blocks{i}, "BlockType");

    if strcmp(blockType, "DataTypeConversion")
        types(i) = string(get_param(blocks{i}, "OutDataTypeStr"));

    elseif strcmp(blockType, "Sum")
        types(i) = string(get_param(blocks{i}, "Inputs"));

    elseif strcmp(blockType, "MinMax")
        types(i) = string(get_param(blocks{i}, "Function")) + ...
        " " + string(get_param(blocks{i}, "Inputs"));

    elseif strcmp(blockType, "S-Function")
         types(i) = string(get_param(blocks{i}, "logicop")) + ...
             " " + string(get_param(blocks{i}, "BitMask"));

    elseif strcmp(blockType, "ArithShift")

        types(i) = string(get_param(blocks{i}, "BitShiftNumber")) + ...
            " " + string(get_param(blocks{i}, "BitShiftDirection"));

    else
        types(i) = "";  % keep blank for other blocks
    end

end

%Create table and write to excel
T = table( ...
    blockNames, ...
    blockOrigName, ...
    positions(:, 1), positions(:, 2), positions(:, 3), positions(:, 4),...
    types, ...
    'VariableNames', ["Name", "BlockName", "x1", "y1", "x2", "y2", "Info"]);

writetable(T, file, "Sheet", "BlockDetails", "WriteMode", "overwrite");

% check if block is there in model or not - debugging names for block
% get_param("fullCANModel/8", "BlockType")
% numel(find_system(model, "BlockType", "S-Function"))



%==================================================================================



%Get all connnections 

% Find all signal lines in the model
lines = find_system(model, "FindAll", "on", "Type", "Line");

fromBlock = strings(numel(lines),1);
fromPort  = zeros(numel(lines),1);
toBlock   = strings(numel(lines),1);
toPort    = zeros(numel(lines),1);

row = 0;

for i = 1:numel(lines)
    lh = lines(i);

    srcPortH = get_param(lh, "SrcPortHandle");
    dstPortH = get_param(lh, "DstPortHandle");

    % Skip unconnected / invalid
    if srcPortH == -1 || isempty(dstPortH) || all(dstPortH == -1)
        continue
    end

    % Source info (one source)
    srcBlkH  = get_param(srcPortH, "Parent");
    srcName  = string(get_param(srcBlkH, "Name"));
    srcNum   = get_param(srcPortH, "PortNumber"); % 1-based

    % Destinations (can be multiple)
    for k = 1:numel(dstPortH)
        if dstPortH(k) == -1, continue, end

        dstBlkH = get_param(dstPortH(k), "Parent");
        dstName = string(get_param(dstBlkH, "Name"));
        dstNum  = get_param(dstPortH(k), "PortNumber"); % 1-based

        row = row + 1;
        fromBlock(row) = srcName;
        fromPort(row)  = srcNum;
        toBlock(row)   = dstName;
        toPort(row)    = dstNum;
    end
end

% Trim unused rows
fromBlock = fromBlock(1:row);
fromPort  = fromPort(1:row);
toBlock   = toBlock(1:row);
toPort    = toPort(1:row);

T = table(fromBlock, fromPort, toBlock, toPort, ...
    'VariableNames', ["FromBlock","FromPort","ToBlock","ToPort"]);

writetable(T, "details.xlsx", "Sheet", "Connections", "WriteMode", "overwrite");


