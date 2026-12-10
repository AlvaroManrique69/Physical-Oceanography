% Autor: Alvaro Manrique Jiménez
% Profundidad de la capa de mezcla (promedio temporal)

clc;
clear;

%% 1. Cargar datos NetCDF4
datos = 'C:\Users\Usuario\Documents\MATLAB\OceanografiaFisica\datos\cmems_mod_glo_phy_anfc_0.083deg_P1D-m_mlotst_90.88W-68.48W_19.91S-2.01S_2026-11-15-2026-12-01_7ba85e72feab8852d51ab4f28bc8f717.nc';

%% 2. Configurar nombres de variables
varDepm = 'mlotst';
varLon  = 'longitude';
varLat  = 'latitude';
varTime = 'time';

%% 3. Leer coordenadas, inspeccionar dimensiones y calcular promedio temporal
lon     = double(ncread(datos, varLon));
lat     = double(ncread(datos, varLat));
infoVar = ncinfo(datos, varDepm);
dims    = {infoVar.Dimensions.Name};

if numel(dims) == 4
    % Típicamente: [lon, lat, depth, time] -> extraemos nivel 1 y todos los tiempos
    ml_all = double(ncread(datos, varDepm, [1 1 1 1], [Inf Inf 1 Inf]));
    ml_all = squeeze(ml_all); % [N_lon, N_lat, N_time]
    MixLay = mean(ml_all, 3, 'omitnan'); % promedio temporal -> [N_lon, N_lat]
    clear ml_all;
elseif numel(dims) == 3
    % Típicamente: [lon, lat, time] -> promedio sobre toda la 3.ª dimensión
    ml_all = double(ncread(datos, varDepm, [1 1 1], [Inf Inf Inf]));
    MixLay = mean(ml_all, 3, 'omitnan');
    clear ml_all;
else
    % Campo estático 2D: [lon, lat]
    MixLay = double(ncread(datos, varDepm));
end

%% 4. Preparar malla 2D
M2D = squeeze(MixLay);

if isvector(lon) && isvector(lat)
    [LON, LAT] = meshgrid(lon, lat);
    if isequal(size(M2D), [numel(lon), numel(lat)])
        Z = M2D';
    elseif isequal(size(M2D), [numel(lat), numel(lon)])
        Z = M2D;
    else
        error('Dimensiones de MixLay (%s) no coinciden con lon (%d) y lat (%d).', ...
            mat2str(size(M2D)), numel(lon), numel(lat));
    end
else
    LON = lon;
    LAT = lat;
    Z   = M2D;
end

%% 5. Graficar promedio de la profundidad de la capa de mezcla
figure('Color', 'w', 'Position', [100 100 850 600]);
pcolor(LON, LAT, Z);
shading flat;

colormap(jet);
cb = colorbar;
cb.Label.String = 'Profundidad (m)';
cb.Label.FontSize = 14;

set(gcf, 'Theme', 'light');
fontname(gcf, 'Times New Roman');
set(gca, 'Color', [0.1 0.1 0.1]);

xlabel('Longitud (°)', 'FontSize', 14);
ylabel('Latitud (°)', 'FontSize', 14);
title('Profundidad de la Capa de Mezcla', 'FontSize', 20);
axis tight;
daspect([1, cosd(mean(lat)), 1]);
grid on;
box on;

% Opcional: fijar límites de color si hay valores extremos por el umbral |dT| = 0.01
% clim([0 100]);