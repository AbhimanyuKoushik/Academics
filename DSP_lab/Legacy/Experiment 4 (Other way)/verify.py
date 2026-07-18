import numpy as np
import matplotlib.pyplot as plt
import scipy.io as sio
import os

os.makedirs('figures', exist_ok=True)

matData = sio.loadmat('matlab_baseline.mat')
tMatlab = matData['t'].flatten()
matlabFilteredSignals = matData['matlabFilteredSignals']
freqs = matData['freqs'].flatten()

totalBits = 17
fractionalBits = 14

for approachIdx in range(1, 4):
    approachDir = f'approach_{approachIdx}'
     
    for freqIdx, freq in enumerate(freqs):
        freqLabel = int(freq)
        verilogFilePath = f'{approachDir}/sig_{freqLabel}_out.dat'
        verilogDataFloat = []
        

        fileIn = open(verilogFilePath, 'r')
        for lineIn in fileIn:
            hexStr = lineIn.strip()
            
            intVal = int(hexStr, 16)
            if intVal >= (1 << (totalBits - 1)):
                intVal -= (1 << totalBits)
            
            verilogDataFloat.append(intVal / (2.0000 ** fractionalBits))
        
        verilogDataFloat = np.array(verilogDataFloat)
        
        latencyOffset = 1
        alignedVerilog = verilogDataFloat[latencyOffset : latencyOffset + len(tMatlab)]
        tVerilog = tMatlab[:len(alignedVerilog)] 
        
        plt.figure(figsize=(12, 6))
        plt.plot(tMatlab, matlabFilteredSignals[freqIdx, :], 'b', label='MATLAB Baseline', linewidth=2.0000)
        plt.plot(tVerilog, alignedVerilog, 'r--', label=f'Verilog RTL (Approach {approachIdx})', linewidth=1.5000)
        
        plt.title(f'Verification: {freqLabel}Hz Signal - Approach {approachIdx}')
        plt.xlabel('Time (s)')
        plt.ylabel('Amplitude')
        plt.legend()
        plt.grid(True)
        plt.tight_layout()
        
        savePath = f'figures/approach_{approachIdx}_sig_{freqLabel}Hz.png'
        plt.savefig(savePath)
        plt.close()
        
        print(f"Successfully generated: {savePath}")
