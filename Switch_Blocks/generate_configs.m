function insert_wrappers_auto()

    mdl = "fullModel";        % your model
    load_system(mdl);
    open_system(mdl);

    % Pick the big subsystem explicitly (recommended)
    bigSS = mdl + "/Subsystem";   % <-- change this
    bigPH = get_param(bigSS, "PortHandles");
    inPorts = bigPH.Inport;

    for p = 1:numel(inPorts)

        lh = get_param(inPorts(p), "Line");
        if lh == -1
            continue
        end

        srcPortH = get_param(lh, "SrcPortHandle");
        dstPortH = inPorts(p);               % the exact destination inport handle we care about

        if srcPortH == -1
            continue
        end

        % Delete original connection
        delete_line(lh);

        % Create wrapper subsystem block
        wrapName = "Wrap_" + p;
        wrapPath = mdl + "/" + wrapName;

        % Create wrapper subsystem block
        wrapName = "Wrap_" + p;
        wrapPath = mdl + "/" + wrapName;
        
        add_block("simulink/Ports & Subsystems/Subsystem", wrapPath);
        
        % --- NEW: place wrapper near the SOURCE block (Constant)
        srcBlkH   = get_param(srcPortH, "Parent");
        srcBlk    = string(getfullname(srcBlkH));
        srcPos    = get_param(srcBlk, "Position");      % [x1 y1 x2 y2]
        
        wrapW = 35;
        wrapH = 25;
        
        gapX = 20;                                      % horizontal gap from source block
        x1 = srcPos(3) + gapX;                           % just to the right of source block
        yMid = round((srcPos(2) + srcPos(4))/2);         % vertical centre of source block
        y1 = yMid - round(wrapH/2);
        
        set_param(wrapPath, "Position", [x1 y1 x1+wrapW y1+wrapH]);



        % Build contents inside wrapper (switch logic)
        build_switch_inside_by_handles(wrapPath);

        % Get wrapper port handles
        wrapPH = get_param(wrapPath, "PortHandles");
        wrapIn  = wrapPH.Inport(1);
        wrapOut = wrapPH.Outport(1);

        % Reconnect using PORT HANDLES (no "Block/Port" strings)
        add_line(mdl, srcPortH, wrapIn,  "autorouting", "on");
        add_line(mdl, wrapOut, dstPortH, "autorouting", "on");
    end

   
end


function build_switch_inside_by_handles(ssPath)

    % Find the default Inport and Outport blocks that come with a new Subsystem
    inBlks  = find_system(ssPath, "SearchDepth", 1, "BlockType", "Inport");
    outBlks = find_system(ssPath, "SearchDepth", 1, "BlockType", "Outport");

    if isempty(inBlks) || isempty(outBlks)
        error("Subsystem %s does not have default Inport/Outport.", ssPath);
    end

    inBlk  = inBlks{1};
    outBlk = outBlks{1};

    % Delete default direct line if it exists
    try
        delete_line(ssPath, "In1/1", "Out1/1");  % ok to keep this as a cleanup
    catch
    end

    % Add blocks (names here do not matter outside this subsystem)
    c0 = ssPath + "/C0";
    c1 = ssPath + "/C1";
    sw = ssPath + "/SW";

    add_block("simulink/Sources/Constant", c0, "Value", "0");
    add_block("simulink/Sources/Constant", c1, "Value", "1");
    add_block("simulink/Signal Routing/Switch", sw, ...
        "Criteria", "u2 > Threshold", ...
        "Threshold", "0");

    % Get PORT HANDLES
    inPH  = get_param(inBlk, "PortHandles");
    outPH = get_param(outBlk, "PortHandles");
    c0PH  = get_param(c0, "PortHandles");
    c1PH  = get_param(c1, "PortHandles");
    swPH  = get_param(sw, "PortHandles");

    % Connect using handles (no "Block/Port" strings)
    % Switch has 3 inputs and 1 output:
    % swPH.Inport(1) = u1, swPH.Inport(2) = u2, swPH.Inport(3) = u3
    add_line(ssPath, c1PH.Outport(1), swPH.Inport(1), "autorouting", "on");  % true path data = 1
    add_line(ssPath, inPH.Outport(1), swPH.Inport(2), "autorouting", "on");  % control = incoming signal
    add_line(ssPath, c0PH.Outport(1), swPH.Inport(3), "autorouting", "on");  % false path data = 0
    add_line(ssPath, swPH.Outport(1), outPH.Inport(1), "autorouting", "on");
end
