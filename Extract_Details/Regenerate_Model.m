model = "Replicated_Model";
file = "details.xlsx";

%new model - delete existing slx to get rid of the warning
modelFile = fullfile(pwd, model + ".slx");
if isfile(modelFile); delete(modelFile); end
if bdIsLoaded(model); close_system(model); end

new_system(model);
open_system(model);

Blocks = readtable(file, "Sheet", "BlockDetails");
Connections = readtable(file, "Sheet", "Connections");

NBlocks = height(Blocks);
NConnections = height(Connections);