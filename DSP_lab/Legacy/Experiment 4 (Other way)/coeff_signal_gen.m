numberOfTaps = 100;
samplingFreq = 10000.0000;
cutoffFreq = 1000.0000;
wn = cutoffFreq / (samplingFreq / 2.0000);

idealCoeffs = fir1(numberOfTaps - 1, wn);

integerBits = 2;
fractionalBits = 14;
totalBits = 1 + integerBits + fractionalBits;

scaledCoeffs = round(idealCoeffs * (2^fractionalBits));
maxVal = (2^(totalBits - 1)) - 1;
minVal = -(2^(totalBits - 1));

scaledCoeffs(scaledCoeffs > maxVal) = maxVal;
scaledCoeffs(scaledCoeffs < minVal) = minVal;

intCoeffs = scaledCoeffs;
negativeIndices = intCoeffs < 0;
intCoeffs(negativeIndices) = intCoeffs(negativeIndices) + (2^totalBits);

hexCharsNeeded = ceil(totalBits / 4.0000);
formatString = sprintf('%%0%dX\\n', hexCharsNeeded);

scriptDir = fileparts(mfilename('fullpath'));
outputPath = fullfile(scriptDir, 'FilterCoeffs.mem');

fileId = fopen(outputPath, 'w');
for idx = 1:length(intCoeffs)
    fprintf(fileId, formatString, intCoeffs(idx));
end
fclose(fileId);

t = 0.0000 : (1.0000/samplingFreq) : 0.1000;
freqs = [950.0000, 1100.0000, 2000.0000];
sigNames = {'sig_950', 'sig_1100', 'sig_2000'};

matlabFilteredSignals = zeros(3, length(t));

for i = 1:3
    idealSig = sin(2.0000 * pi * freqs(i) * t);
    
    scaledSig = round(idealSig * (2^fractionalBits));
    scaledSig(scaledSig > maxVal) = maxVal;
    scaledSig(scaledSig < minVal) = minVal;
    
    floatCoeffsForSim = scaledCoeffs / (2^fractionalBits);
    floatSigForSim = scaledSig / (2^fractionalBits);
    matlabFilteredSignals(i, :) = filter(floatCoeffsForSim, 1, floatSigForSim);
    
    hexSig = scaledSig;
    negativeIndicesSig = hexSig < 0;
    hexSig(negativeIndicesSig) = hexSig(negativeIndicesSig) + (2^totalBits);
    
    fileName = fullfile(scriptDir, sprintf('%s.dat', sigNames{i}));
    sigFileId = fopen(fileName, 'w');
    for k = 1:length(hexSig)
        fprintf(sigFileId, formatString, hexSig(k));
    end
    fclose(sigFileId);
end

save(fullfile(scriptDir, 'matlab_baseline.mat'), 't', 'matlabFilteredSignals', 'freqs');