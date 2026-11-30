# Timelines

**Timelines** are a way to route and plan playthroughs/speedruns, using an ordered structure with different actions.


## Making a Timeline
In the Timelines tab of this map, select "Add New Timeline"
Choose a name for your timeline in the box
Select the room that mio should start in (ST_security_fall_P1 is default)
After this, add more objects to the timeline using the buttons at the end:

### Go To (Move)
This is a timeline object used to move mio to a different room.
After adding it, just choose the room id from the dropdown (or search/paste it).
The way to add this from the map tab is just a button in the box for room information.

### Pick Up (Acquire)
This is a timeline object used to have mio pick up an item, moving mio to the room that the item is in and giving it to her.
After adding it, just choose the location name from the dropdown (or search/paste it).
The way to add this from the map tab is just a button in the box for location information.

### Checkpoint At (Save)
This is a timeline object used when mio should sit at a checkpoint.
After adding it, just choose the room id from the dropdown (or search/paste it).
The way to add this from the map tab is just a button in the box for room information.

### Teleport To (Warp)
This is a timeline object used to teleport mio to another room (overseers/breaking logical paths).
After adding it, just choose the room id from the dropdown (or search/paste it).
The way to add this from the map tab is just a button in the box for room information.

### Quitout (Quit)
This is a timeline object used when a quitout should occur. Quitouts make mio move to the last checkpoint.
The way to add this from the map tab is a button in the timeline playback section.

### Notes (Note)
This is a timeline object used for note taking.

After that, click save to store the data (you can also use download when using the web version)


## Importing a Timeline
Simply put the file into the Timelines folder.
There is a button to access this folder in the Timelines tab, and it should be at this path: %APPDATA%/MioInteractiveMap/Data/Timelines


## Using a Timeline
In the Timelines tab, press the "Set as Active" button for the timeline of your choosing.
In the Map tab, expand the "Timeline" dropdown. This is the playback section you can use to view the route.
The "Current" number shows in what place in time you are currently at. 
You can move foreward or backward using the arrows, or just progress by pressing the play button.
Adjust the speed at which the play button moves through time using the "Speed" slider.
Once you are done and want to reset the map, you can click the "Disable" button.
