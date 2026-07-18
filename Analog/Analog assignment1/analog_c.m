fs = 4500000;
t = 0:1/fs:1;
f0 = 5000;
cutoff = 8000;
y = zeros(size(t));

for index = 1:2:400
    f = index * f0;
    term = (4/pi) * (1/index) * sin(2*pi*f*t);
    y = y + term;
end

filtered_y = lowpass_filter(y, fs, cutoff);

samples_to_plot = round(5 * (fs/f0)); 

plot(t(1:samples_to_plot), filtered_y(1:samples_to_plot));
hold on
plot(t(1:samples_to_plot), y(1:samples_to_plot), '-');
hold off

title('Filtered square wave')
xlabel('Time (s)')
ylabel('Amplitude')
grid on

function signal_out = lowpass_filter(signal_in, fs, f_cutoff)
    N = length(signal_in);
    fourier_transform = fft(signal_in);
    
    f = (0:N-1) * (fs/N);
    f_mag = f;
    f_mag(f > fs/2) = fs - f(f > fs/2);
    gain = zeros(size(f));
    
    gain(f_mag <= f_cutoff) = 1;
    gain(f_mag > f_cutoff) = 0;
    
    signal_out = real(ifft(fourier_transform .* gain));
end