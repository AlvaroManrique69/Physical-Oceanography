clear
clc

%% 1. Definir la ruta del archivo
datos = 'C:\Users\Usuario\Documents\MATLAB\OceanografiaFisica\datos\cmems_mod_glo_phy-thetao_anfc_0.083deg_P1D-m_thetao_90.88W-68.48W_19.91S-2.01S_0.49-600.00m_2026-11-15-2026-12-01_13615eb7bd40b592a925140e7e6072db.nc';

%% 2. Configurar nombres de variables (ajusta según tu ncdisp)
varTemp  = 'thetao';
varLon   = 'longitude';
varLat   = 'latitude';
varTime  = 'time';

%% 3. Leer coordenadas e inspeccionar dimensiones
lon = double(ncread(datos, varLon));
lat = double(ncread(datos, varLat));
infoVar = ncinfo(datos, varTemp);
dims = {infoVar.Dimensions.Name};

%% 4. Leer toda la serie temporal y calcular el promedio en el tiempo
idxProf = 1; % Nivel de profundidad (1 = superficie)

if numel(dims) == 4
    % Dimensiones: [lon, lat, depth, time] -> extraemos el nivel idxProf y todos los tiempos
    temp_all = double(ncread(datos, varTemp, [1 1 idxProf 1], [Inf Inf 1 Inf]));
    temp_all = squeeze(temp_all); % [N_lon, N_lat, N_time]
    temp = mean(temp_all, 3, 'omitnan'); % promedio temporal -> [N_lon, N_lat]
    clear temp_all;
elseif numel(dims) == 3
    % Dimensiones: [lon, lat, time] -> promedio sobre toda la 3.ª dimensión
    temp_all = double(ncread(datos, varTemp, [1 1 1], [Inf Inf Inf]));
    temp = mean(temp_all, 3, 'omitnan');
    clear temp_all;
else
    % Campo estático 2D: [lon, lat]
    temp = double(ncread(datos, varTemp));
end

% Convertir Kelvin a Celsius si las unidades lo indican
try
    unidades = ncreadatt(datos, varTemp, 'units');
    if contains(lower(unidades), 'k')
        temp = temp - 273.15;
    end
catch
    % Si no existe el atributo 'units', asume grados Celsius
end

%% 5. Preparar malla y graficar isotermas promedio
if isvector(lon) && isvector(lat)
    [LON, LAT] = meshgrid(lon, lat);
    Z = temp';
else
    LON = lon;
    LAT = lat;
    Z = temp;
end

tMin = floor(min(Z(:), [], 'omitnan'));
tMax = ceil(max(Z(:), [], 'omitnan'));
niveles = tMin:0.5:tMax;

figure('Color', 'w', 'Position', [100 100 850 600]);

% 1. Fondo de temperatura promedio continua
contourf(LON, LAT, Z, 50, 'LineStyle', 'none');
hold on;

% 2. Superponer las líneas de las isotermas
[C, h] = contour(LON, LAT, Z, niveles, 'LineColor', 'k', 'LineWidth', 0.8);

% 3. Añadir etiquetas numéricas a las isotermas
clabel(C, h, 'FontSize', 8, 'Color', 'k', 'LabelSpacing', 300);

% Estética del mapa y barra de color
colormap(turbo);
set(gcf, 'Theme', 'light');
cb = colorbar;
cb.Label.String = 'Temperatura (°C)';
cb.Label.FontSize = 14;
fontname(gcf, 'Times New Roman');

hAxes = findobj(gcf, 'Type', 'axes');
hAxes.Color = [0, 0, 0];
xlabel('Longitud (°)', 'FontSize', 14);
ylabel('Latitud (°)', 'FontSize', 14);
title('Temperatura a 70 metros', 'FontSize', 20);
axis equal tight;
daspect([1, cosd(mean(lat)), 1]);
grid on;
box on;
hold off;