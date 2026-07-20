% Gas Dynamics
% Alexandre Lopes & Hernani Maquina
% Error Analysis

clear; clc; close all;

file_ansys  = 'ansys_step500_merged_curves_origin_ready.xlsx';
file_matlab = 'sod_theoretical_matlab_SI_centered_1000pts.xlsx';
file_nasa_s1= 'nasa_sod_reference_values_SI_centered.xlsx';
file_nasa_ex= 'nasa_sod_reference_values_SI_centered_FIXED.xlsx';

% ANSYS
opts_ansys = detectImportOptions(file_ansys);
opts_ansys.VariableNamesRange = 'A4';
opts_ansys.DataRange = 'A5';
ansys_data = readtable(file_ansys, opts_ansys);
ansys_data.Properties.VariableNames = {'x_m', 'pressure_Pa', 'density_kg_m3', 'temperature_K', 'velocity_m_s', 'Mach'};
x_ansys = ansys_data.x_m;

% Theoretical
matlab_data = readtable(file_matlab);

% NASA Study #1
nasa_s1_data = readtable(file_nasa_s1, 'Sheet', 'NASA_Study1_WindUS_SI');

% NASA Exact (Control Group)
opts_nasa = detectImportOptions(file_nasa_ex, 'Sheet', 'Origin_Plot_Pairs');
opts_nasa.VariableNamesRange = 'A3';
opts_nasa.DataRange = 'A4';
nasa_ex_data = readtable(file_nasa_ex, opts_nasa);

% Error Calculation with Baseline = NASA Exact
vars = {'pressure_Pa', 'density_kg_m3', 'temperature_K', 'velocity_m_s', 'Mach'};
var_titles = {'Pressure', 'Density', 'Temperature', 'Axial Velocity', 'Mach Number'};

color_ansys  = [0.8500, 0.3250, 0.0980];
color_s1     = [0.0000, 0.4470, 0.7410];
color_matlab = [0.4660, 0.6740, 0.1880];

fprintf('Deviation from control group)\n');

for i = 1:length(vars)
    v = vars{i};
    y_ansys = ansys_data.(v);
    
    [x_mat_unq, idx_mat] = unique(matlab_data.x_m);
    y_mat_unq = matlab_data.(v)(idx_mat);
    y_matlab_interp = interp1(x_mat_unq, y_mat_unq, x_ansys, 'linear', 'extrap');
    
    [x_s1_unq, idx_s1] = unique(nasa_s1_data.x_m);
    y_s1_unq = nasa_s1_data.(v)(idx_s1);
    y_s1_interp = interp1(x_s1_unq, y_s1_unq, x_ansys, 'linear', 'extrap');
    
    if strcmp(v, 'pressure_Pa')
        x_ex = nasa_ex_data.x_m_pressure; y_ex = nasa_ex_data.NASA_exact_pressure_Pa;
    elseif strcmp(v, 'density_kg_m3')
        x_ex = nasa_ex_data.x_m_density;  y_ex = nasa_ex_data.NASA_exact_density_kg_m3;
    elseif strcmp(v, 'temperature_K')
        x_ex = nasa_ex_data.x_m_temperature; y_ex = nasa_ex_data.NASA_exact_derived_temperature_K;
    elseif strcmp(v, 'velocity_m_s')
        x_ex = nasa_ex_data.x_m_velocity; y_ex = nasa_ex_data.NASA_exact_velocity_m_s;
    elseif strcmp(v, 'Mach')
        x_ex = nasa_ex_data.x_m_Mach;     y_ex = nasa_ex_data.NASA_exact_Mach;
    end
    
    valid_idx = ~isnan(x_ex) & ~isnan(y_ex);
    [x_ex_unq, idx_ex] = unique(x_ex(valid_idx));
    y_ex_unq = y_ex(valid_idx);
    y_ex_unq = y_ex_unq(idx_ex);
    y_exact_interp = interp1(x_ex_unq, y_ex_unq, x_ansys, 'linear', 'extrap');
    
    if strcmp(v, 'velocity_m_s') || strcmp(v, 'Mach')
        
        err_ansys  = abs(y_ansys - y_exact_interp);
        err_s1     = abs(y_s1_interp - y_exact_interp);
        err_matlab = abs(y_matlab_interp - y_exact_interp);
        
        ylabel_str = 'Absolute Deviation |Model - Exact|';
        is_relative = false;
        
        if strcmp(v, 'Mach')
            unit_str = '';
        else
            unit_str = 'm/s';
        end
        
    else
        
        err_ansys  = abs((y_ansys - y_exact_interp) ./ y_exact_interp) * 100;
        err_s1     = abs((y_s1_interp - y_exact_interp) ./ y_exact_interp) * 100;
        err_matlab = abs((y_matlab_interp - y_exact_interp) ./ y_exact_interp) * 100;
        
        ylabel_str = 'Relative Deviation from Exact (%)';
        is_relative = true;
        unit_str = '%';
    end
    
    ansys_mean = mean(err_ansys, 'omitnan');
    ansys_max  = max(err_ansys, [], 'omitnan');
    ansys_std  = std(err_ansys, 'omitnan');
    
    s1_mean = mean(err_s1, 'omitnan');
    s1_max  = max(err_s1, [], 'omitnan');
    s1_std  = std(err_s1, 'omitnan');
    
    matlab_mean = mean(err_matlab, 'omitnan');
    matlab_max  = max(err_matlab, [], 'omitnan');
    matlab_std  = std(err_matlab, 'omitnan');

    fprintf('%s:\n', upper(var_titles{i}));
    fprintf('ANSYS Fluent   : Mean = %8.4f %s | Max = %8.4f %s | Std Dev = %8.4f %s\n', ansys_mean, unit_str, ansys_max, unit_str, ansys_std, unit_str);
    fprintf('NASA Study #1  : Mean = %8.4f %s | Max = %8.4f %s | Std Dev = %8.4f %s\n', s1_mean, unit_str, s1_max, unit_str, s1_std, unit_str);
    fprintf('MATLAB Analyt. : Mean = %8.4f %s | Max = %8.4f %s | Std Dev = %8.4f %s\n\n', matlab_mean, unit_str, matlab_max, unit_str, matlab_std, unit_str);
    
    figure('Name', ['Deviation from Exact: ' var_titles{i}], 'Color', 'w', 'Position', [100 100 800 500]);
    plot(x_ansys, err_ansys, '-', 'Color', color_ansys, 'LineWidth', 2.0); hold on; grid on;
    plot(x_ansys, err_s1, '--', 'Color', color_s1, 'LineWidth', 2.0);
    plot(x_ansys, err_matlab, ':', 'Color', color_matlab, 'LineWidth', 2.0);
    
    title(sprintf('%s Deviation vs NASA Exact Solution', var_titles{i}), 'FontSize', 14, 'FontWeight', 'bold');
    xlabel('Position x [m]', 'FontSize', 12, 'FontWeight', 'bold');
    ylabel(ylabel_str, 'FontSize', 12, 'FontWeight', 'bold');
    legend('ANSYS Fluent', 'NASA Study #1 (Wind-US)', 'MATLAB Analytical', 'Location', 'best', 'FontSize', 11);
    
    % X-Axis Limits
    xlim([-0.15 0.15]);
    
    % Caps Y-axis for relative errors so the spike doesn't hide the plateau
    if is_relative
        ylim([0 30]); 
    end
end