// ============================================================================
//  Brightfield ND2  ->  Green channel   (batch, multiposition)
// ----------------------------------------------------------------------------
//  Your H&E brightfield ND2s open as 3-channel composite hyperstacks
//  (8-bit per channel, ~0.18 um/px). Channel 2 = GREEN, which gives the best
//  contrast for the pink/violet stain on a light background.
//
//  This macro opens every .nd2 in a folder, pulls the green channel from
//  EVERY position (series) in each file, and saves it as a calibrated TIFF.
//  The embedded pixel scale is preserved.
//
//  RUN:  Plugins > Macros > Run...  then pick this .ijm file.
// ============================================================================

inDir  = getDirectory("Choose the INPUT folder (.nd2 files)");
outDir = getDirectory("Choose an OUTPUT folder (green-channel TIFFs)");

setBatchMode(true);

list   = getFileList(inDir);
nFiles = 0;
nOut   = 0;

for (f = 0; f < list.length; f++) {
    if (endsWith(toLowerCase(list[f]), ".nd2")) {
        processND2(inDir + list[f], list[f], outDir);
        nFiles++;
    }
}

setBatchMode(false);
print("Done. " + nFiles + " ND2 file(s) -> " + nOut + " green-channel image(s).");

// ----------------------------------------------------------------------------
function processND2(path, name, outDir) {
    base = substring(name, 0, lastIndexOf(name, "."));

    // how many positions (series) are in this file?
    run("Bio-Formats Macro Extensions");
    Ext.setId(path);
    Ext.getSeriesCount(nSeries);
    Ext.close();

    for (s = 1; s <= nSeries; s++) {
        run("Bio-Formats Importer",
            "open=[" + path + "] color_mode=Default view=Hyperstack " +
            "stack_order=XYCZT series_" + s);

        makeGreen();   // leaves the green image as the active image

        if (nSeries > 1)
            outName = base + "_s" + IJ.pad(s, 2) + "_green";
        else
            outName = base + "_green";

        saveAs("Tiff", outDir + outName + ".tif");
        nOut++;        // global counter, set up before the file loop

        closeAll();
    }
}

// ----------------------------------------------------------------------------
//  Reduce the open image to its green channel (batch-mode safe; no reliance
//  on fragile "(green)" window names).
function makeGreen() {
    getDimensions(w, h, channels, slices, frames);

    if (bitDepth() == 24) {
        // Fallback: a true packed RGB image -> green slice of an RGB stack
        run("RGB Stack");                              // 1=R  2=G  3=B
        run("Duplicate...", "title=GREEN duplicate range=2-2");
    } else if (channels >= 3) {
        // Your ND2s: 3-channel composite -> channel 2 is green
        run("Duplicate...", "title=GREEN duplicate channels=2-2");
    } else {
        // Single-channel image: nothing to split, keep as-is
        rename("GREEN");
    }
}

// ----------------------------------------------------------------------------
function closeAll() {
    while (nImages > 0) { selectImage(nImages); close(); }
}
