%% Path
model = "fullModel";
if bdIsLoaded(model); close_system(model); end
load_system(model);
open_system(model);


subsystems = {'Mux_00', 'Mux_02'};


%% Apply to each subsystem in the list
for s = 1:numel(subsystems)
    subsystem = subsystems{s};
    apply_wrappers_to_subsystem(model, subsystem);
end


function apply_wrappers_to_subsystem(model, subsystem)

    workingSS = model + '/' + subsystem;
    ConnectedSS = workingSS + '/' + subsystem;
    
    
    topBlocks = find_system(workingSS, "Type", "Block");
    
    
    ph = get_param(ConnectedSS, "PortHandles");
    
    %%
    gap = 30; % gap between source block and wrapper
    w = 30;
    h = 10;
    
    %push blocks forward
    offset = 50;
    Mux = workingSS + '/Mux';
    Out1 = workingSS + '/Out1';
    
    blocks_to_shift = [ConnectedSS, Mux, Out1];
    
    for i = 1:numel(blocks_to_shift)
        pos = get_param(blocks_to_shift(i), "Position");
        set_param(blocks_to_shift(i), "Position", ...
            [pos(1)+offset pos(2) pos(3)+offset pos(4)]);
    end
    
    %% 
    NoLines = 0;
    for i = 1:numel(ph.Inport)
        line = get_param(ph.Inport(i), "Line");
        if line == -1
            continue
        end
    
        %No of lines
        NoLines = NoLines + 1;
    
        %Source
        srcPH  = get_param(line, "SrcPortHandle");
        srcBlk = string(get_param(srcPH, "Parent"));
        %% pass value into subsystem
        srcType = string(get_param(srcBlk, "BlockType"));
        if srcType ~= "Constant"
            error("Source block %s is not a Constant. BlockType=%s", srcBlk, srcType);
        end
        
        srcValue = string(get_param(srcBlk, "Value")); 
    
        %%
        srcPortNum = get_param(srcPH, "PortNumber");
    
        %Destination
        dstPH = get_param(line, "DstPortHandle");
        dstBlk = string(get_param(dstPH(1), "Parent"));
        dstPortNum = get_param(dstPH(1), "PortNumber");
    
        
        %delete line
        delete_line(line);
    
    
        src_block_pos = get_param(srcBlk, "Position"); % [x1 y1 x2 y2]
        x1 = src_block_pos(3) + gap;
        y1 = src_block_pos(2) + 5; % +5 to align with port connection
        x2 = x1 + w;
        y2 = y1 + h;
    
        wrapPath = workingSS + "/Wrap_" + string(i);
        
        add_block("simulink/Ports & Subsystems/Subsystem", wrapPath, ...
            "ShowName", "off", ...
            "Position", [x1 y1 x2 y2]);
        
        wrapPH = get_param(wrapPath, "PortHandles");
    
        %% --- create switch block inside subsystem
        inBlkPath = wrapPath + '/In1';
        outBlkPath = wrapPath + '/Out1';
    
        % 1) Delete the default internal connection (In1 -> Out1) if it exists
        inPH_int = get_param(inBlkPath, "PortHandles");
        lh_int = get_param(inPH_int.Outport(1), "Line");
        if lh_int ~= -1
            delete_line(lh_int);
        end
    
        % 2) Add blocks inside the wrapper
        C = wrapPath + "/C";
        B = wrapPath + "/B";
        SW   = wrapPath + "/SW";
        
        add_block("simulink/Sources/Constant", C, ...
            "Value", srcValue, ...
            "ShowName", "off", ...
            "Position", [175 142 290 158]);
        
        add_block("simulink/Sources/Constant", B, ...
            "Value", "1", ...
            "ShowName", "off", ...
            "Position", [175 192 290 208]);
        
        add_block("simulink/Signal Routing/Switch", SW, ...
            "Threshold", "0.5", ...
            "ShowName", "off", ...
            "Criteria", "u2 ~= 0", ...
            "Position", [335 127 370 273]);
    
        set_param(inBlkPath, "Position", [260 243 290 257]);
        set_param(outBlkPath, "Position", [405 193 435 207]);
    
        add_line(wrapPath, 'C/1', 'SW/1');
        add_line(wrapPath, 'B/1', 'SW/2');
        add_line(wrapPath,  'In1/1', 'SW/3');
        add_line(wrapPath,  'SW/1', 'Out1/1');
     
    
    
        %% --Outer System
        add_line(workingSS, srcPH, wrapPH.Inport(1));
        add_line(workingSS, wrapPH.Outport, dstPH);
    
    end
end