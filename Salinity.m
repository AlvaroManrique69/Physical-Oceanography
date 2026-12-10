clear
clc

%% 1. Definir la ruta del archivo
datos = 'C:\Users\Usuario\Documents\MATLAB\OceanografiaFisica\datos\cmems_mod_glo_phy-so_anfc_0.083deg_P1D-m_so_90.88W-68.48W_19.91S-2.01S_0.49-600.00m_2026-11-15-2026-12-01_cbffbd6e50a2c7fcbb27cf74d12c4d61.nc';

%% 2. Configurar nombres de variables (ajusta según tu ncdisp)
varS     = 'so';
varLon   = 'longitude';
varLat   = 'latitude';
varTime  = 'time';

%% 3. Leer coordenadas e inspeccionar dimensiones
lon = double(ncread(datos, varLon));
lat = double(ncread(datos, varLat));
infoVar = ncinfo(datos, varS);
dims = {infoVar.Dimensions.Name};

%% 4. Leer toda la serie temporal y calcular el promedio en el tiempo
idxProf = 1; % Nivel de profundidad (1 = superficie)

if numel(dims) == 4
    % Dimensiones: [lon, lat, depth, time] -> extraemos idxProf y todos los tiempos
    sal_all = double(ncread(datos, varS, [1 1 idxProf 1], [Inf Inf 1 Inf]));
    sal_all = squeeze(sal_all); % [N_lon, N_lat, N_time]
    sal = mean(sal_all, 3, 'omitnan'); % promedio temporal -> [N_lon, N_lat]
    clear sal_all;
elseif numel(dims) == 3
    % Dimensiones: [lon, lat, time] -> promedio sobre toda la 3.ª dimensión
    sal_all = double(ncread(datos, varS, [1 1 1], [Inf Inf Inf]));
    sal = mean(sal_all, 3, 'omitnan');
    clear sal_all;
else
    % Campo estático 2D: [lon, lat]
    sal = double(ncread(datos, varS));
end

%% 5. Preparar malla y graficar promedio de SSM (pcolor)
if isvector(lon) && isvector(lat)
    [LON, LAT] = meshgrid(lon, lat);
    Z = sal';
else
    LON = lon;
    LAT = lat;
    Z = sal;
end
%%
figure('Color', 'w', 'Position', [100 100 850 600]);
pcolor(LON, LAT, Z);
shading flat;

colormap(jet);
cb = colorbar;
cb.Label.String = 'Salinidad promedio (PSU)';
cb.Label.FontSize = 11;

xlabel('Longitud (°)');
ylabel('Latitud (°)');
title('Salinidad Superficial del Mar Promedio (SSM)', 'FontSize', 18);
axis tight;
daspect([1, cosd(mean(lat)), 1]);
grid on;
box on;

%% 6. Graficar promedio de SSM con contornos (isohalinas)
sMin = floor(min(Z(:), [], 'omitnan') * 10) / 10;
sMax = ceil(max(Z(:), [], 'omitnan') * 10) / 10;
niveles = sMin:0.2:sMax; % ajusta el paso (ej. 0.2 o 0.5) según el rango de salinidad

figure('Color', 'w', 'Position', [100 100 850 600]);

% 1. Fondo de salinidad promedio continua
contourf(LON, LAT, Z, 50, 'LineStyle', 'none');
hold on;

% 2. Superponer las líneas de contorno (isohalinas)
[C, h] = contour(LON, LAT, Z, niveles, 'LineColor', 'k', 'LineWidth', 0.8);

% 3. Añadir etiquetas numéricas a los contornos
clabel(C, h, 'FontSize', 8, 'Color', 'k', 'LabelSpacing', 300);

% Estética del mapa y barra de color
colormap(turbo);
set(gcf, 'Theme', 'light');
cb = colorbar;
cb.Label.String = 'Salinidad (PSU)';
cb.Label.FontSize = 14;
fontname(gcf, 'Times New Roman');

hAxes = findobj(gcf, 'Type', 'axes');
hAxes.Color = [0, 0, 0];
xlabel('Longitud (°)', FontSize=14);
ylabel('Latitud (°)', FontSize=14);
title('Salinidad Superficial del Mar (SSM)', 'FontSize', 20);
axis tight;
daspect([1, cosd(mean(lat)), 1]);
grid on;
box on;
hold off;