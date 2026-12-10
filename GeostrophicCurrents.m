clc; clear;
%%
file = 'C:\Users\Usuario\Documents\MATLAB\OceanografiaFisica\datos\cmems_obs-sl_glo_phy-ssh_nrt_allsat-l4-duacs-0.125deg_P1D_ugos-vgos_90.88W-68.48W_19.91S-2.01S_2026-11-15-2026-12-01_7aad6d38e25ec1415207dfe6bbfb27d6.nc';
%%
% 1. Leer coordenadas y tiempo
lon = ncread(file, 'longitude');
lat = ncread(file, 'latitude');
tiempo = ncread(file, 'time');
%%
% 2. Leer toda la serie temporal de U y V: [N_lon, N_lat, N_time]
u_all = ncread(file, 'ugos');
v_all = ncread(file, 'vgos');

% Promedio en el tiempo (3.ª dimensión) ignorando NaN -> [N_lon, N_lat]
u = mean(u_all, 3, 'omitnan');
v = mean(v_all, 3, 'omitnan');
clear u_all v_all; % libera memoria si el archivo es grande
%%
% 3. Calcular rapidez y dirección promedio
rapidez = hypot(u, v);
direccion = mod(atan2d(u, v), 360); % Grados respecto al Norte (0°=N, 90°=E)
%%
% 4. Crear malla de coordenadas y graficar
[LON, LAT] = meshgrid(lon, lat);
u_plot = u';
v_plot = v';
rapidez_plot = rapidez';

figure('Color', 'w');

% Mapa de fondo con la rapidez promedio
pcolor(LON, LAT, rapidez_plot);
shading interp;
colormap('turbo');
c = colorbar;
c.Label.String = 'Velocidad de corriente geostrófica (m/s)';
c.Label.FontSize = 14;

hold on;

% Superponer vectores promedio
salto = 3;
quiver(LON(1:salto:end, 1:salto:end), ...
    LAT(1:salto:end, 1:salto:end), ...
    u_plot(1:salto:end, 1:salto:end), ...
    v_plot(1:salto:end, 1:salto:end), ...
    1.5, 'k');

set(gcf, 'Theme', 'light');
fontname(gcf, 'Times New Roman');
set(gcf, 'Units', 'pixels', 'Position', [100, 100, 1100, 650]);
xlabel('Longitud (°)', 'FontSize', 14);
ylabel('Latitud (°)', 'FontSize', 14);
title('Corrientes Geostróficas Superficiales', 'FontSize', 20);
axis tight;
daspect([1, cosd(mean(lat)), 1]);

hAxes = findobj(gcf, 'Type', 'axes');
set(hAxes, 'Color', [0, 0, 0]);
