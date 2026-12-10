clc,
clear,

%% 1. Definir la ruta del archivo
datos = 'C:\Users\Usuario\Documents\MATLAB\OceanografiaFisica\datos\cmems_mod_glo_phy-thetao_anfc_0.083deg_P1D-m_thetao_90.88W-68.48W_19.91S-2.01S_0.49-600.00m_2026-11-15-2026-12-01_13615eb7bd40b592a925140e7e6072db.nc';


%% 1. Leer coordenadas y calcular promedio temporal de temperatura
lon   = ncread(datos, 'longitude');
lat   = ncread(datos, 'latitude');
depth = ncread(datos, 'depth');

% Leer toda la serie temporal: [N_lon, N_lat, N_depth, N_time]
T4D = ncread(datos, 'thetao');

% Promedio a lo largo del tiempo (4.ª dimensión) ignorando NaN -> [N_lon, N_lat, N_depth]
T3D_prom = mean(T4D, 4, 'omitnan');
clear T4D; % libera memoria si el archivo es grande

%% 2. Definir transecto perpendicular a la costa
n_pts   = 100;
lon_sec = linspace(-81.23, -84.75, n_pts); % de cerca de la costa hacia el oeste
lat_sec = linspace(-5, -5, n_pts);

lon_sec1 = linspace(-81.18, -84.07, n_pts); % de cerca de la costa hacia el oeste
lat_sec1 = linspace(-5.4, -9, n_pts);

% Distancia acumulada desde el punto inicial en km (aproximación local)
R_tierra = 6371;
dlat = deg2rad(lat_sec - lat_sec(1));
dlon = deg2rad(lon_sec - lon_sec(1)) .* cosd(mean(lat_sec));
dist_km = R_tierra * hypot(dlon, dlat);

%% 3. Interpolar horizontalmente en cada nivel de profundidad
[LON, LAT] = meshgrid(lon, lat); % tamaño [N_lat, N_lon]
n_dep = numel(depth);
T_sec = nan(n_dep, n_pts);

for k = 1:n_dep
    Tk_2d = T3D_prom(:, :, k)'; % transponer a [N_lat, N_lon] para coincidir con LON, LAT
    T_sec(k, :) = interp2(LON, LAT, Tk_2d, lon_sec1, lat_sec1, 'linear');
end

%% 4. Graficar sección vertical promedio con etiquetas de isotermas
[DIST_grid, DEP_grid] = meshgrid(dist_km, depth);

figure('Color', 'w'); % o 'k' si también quieres el marco exterior de la figura en negro
ax = axes;
pcolor(ax, DIST_grid, DEP_grid, T_sec);
shading(ax, 'interp');
set(ax, 'YDir', 'reverse', 'Color', [0, 0, 0]); % Fondo de los ejes en negro
colormap(ax, 'jet');

c = colorbar(ax);
c.Label.String = 'Temperatura (°C)';
c.Label.FontSize = 14;

hold(ax, 'on');
niveles_iso = 14:2:28;
[C, h_iso] = contour(ax, DIST_grid, DEP_grid, T_sec, niveles_iso, 'k', 'LineWidth', 0.8);
clabel(C, h_iso, 'FontSize', 9, 'Color', 'k', 'LabelSpacing', 250);

fontname(gcf, 'Times New Roman');
set(gcf, 'Theme', 'light');
xlabel(ax, 'Distancia perpendicular a la costa (km)', 'FontSize', 14);
ylabel(ax, 'Profundidad (m)', 'FontSize', 14);
title(ax, 'Sección vertical de temperatura - Latitud 5 º S', 'FontSize', 20);


%% 5. Diagrama de dispersión: Profundidad vs. Temperatura de la sección
% Expandir profundidad al tamaño de T_sec [N_dep, n_pts]
DEP_sec = repmat(depth(:), 1, n_pts);

% Vectorizar y filtrar valores NaN (por ejemplo, celdas bajo el fondo marino)
validos = ~isnan(T_sec) & ~isnan(DEP_sec);
T_disp   = T_sec(validos);
DEP_disp = DEP_sec(validos);

figure('Color', 'w');
ax_sc = axes;
scatter(ax_sc, T_disp, DEP_disp, 18, T_disp, 'filled', 'MarkerFaceAlpha', 0.65);

set(ax_sc, 'YDir', 'reverse'); % Profundidad hacia abajo (0 m arriba)
colormap(ax_sc, 'jet');
c_sc = colorbar(ax_sc);
c_sc.Label.String = 'Temperatura (ºC)';
c_sc.Label.FontSize = 14;

grid(ax_sc, 'on');
box(ax_sc, 'on');
fontname(gcf, 'Times New Roman');
set(gcf, 'Theme', 'light');
xlabel(ax_sc, 'Temperatura potencial (°C)', 'FontSize', 14);
ylabel(ax_sc, 'Profundidad (m)', 'FontSize', 14);
title(ax_sc, 'Temperatura de la columna de agua en la sección Punta Falsa', 'FontSize', 20);
pbaspect(ax_sc, [1, 1, 1]);%Aspecto normal del mapa no achatado