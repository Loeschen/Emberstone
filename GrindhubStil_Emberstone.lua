-- Grindhub-Stil für Emberstone
-- Emberstone hat seit 1.19 sein eigenes Aussehen („Glut“), genau wie Grindkeep.
-- Der gemeinsame Schalter lässt es deshalb in Ruhe. Angemeldet bleibt es,
-- damit die Auswahl für die anderen Addons weiter unverändert läuft.
local GS = _G.GrindhubStil
if not GS then return end
GS:Register("Emberstone", function() end)
