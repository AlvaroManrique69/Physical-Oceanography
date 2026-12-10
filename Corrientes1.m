%TOTAL CURRENTS 
%SOURCE=NEMO (NUMERICAL MODELLING OUTPUTS)
%FIELD=PHYSICAL OCEANOGRAPHY
%AUTHOR=ALVARO MANRIQUE
%%
clc
clear
%% 0. Uploading the file NETCDF4
file = 'C:\Users\Usuario\Documents\MATLAB\OceanografiaFisica\datos\cmems_mod_glo_phy-cur_anfc_0.083deg_P1D-m_uo-vo_90.88W-68.48W_19.91S-2.01S_0.49-5727.92m_2026-11-15-2026-12-01_ed29ba289b3ff04dba75f8579f77bf74.nc ';
%%
ncdisp('example.nc') %This function allow you to inspect and know the names and dimension of the NETCDF4 variable you have uploaded.
%%
% 1. Read coordinates and time (adjust the names of the variables according to ncdisp)
lon = ncread(file, 'longitude');
lat = ncread(file, 'latitude');
tiempo = ncread(file, 'time');
%% 1.1 If you want to work with the average of a variable (Currents)
%Mean of the variable
% 2. Read the full temporal series of U y V: [N_lon, N_lat, N_time]
u_all = ncread(file, 'uo');
v_all = ncread(file, 'vo');

% Mean in time (3.ª dimension) ignoring NaN -> [N_lon, N_lat]
u = mean(u_all, 3, 'omitnan');
v = mean(v_all, 3, 'omitnan');
clear u_all v_all; % free up memory if the file size is too big

% Read surface layer (índice 3 = 1) for all the times (índice 4 = Inf)
u_sup = squeeze(ncread(file, 'uo', [1 1 1 1], [Inf Inf 1 Inf])); % [N_lon, N_lat, N_time]
v_sup = squeeze(ncread(file, 'vo', [1 1 1 1], [Inf Inf 1 Inf]));

% Average in time (3.ª dimensión)
u = mean(u_sup, 3, 'omitnan'); % queda 2D: [N_lon, N_lat]
v = mean(v_sup, 3, 'omitnan');
clear u_sup v_sup;

%%
% 2. Leer componentes U y V
% Si el archivo tiene 4D (lon, lat, profundidad, tiempo), puedes extraer un corte específico:
% Ejemplo: todos los lon/lat, capa superficial (1), primer paso de tiempo (1)
u = ncread(file, 'uo', [1 1 1 1], [Inf Inf 1 1]);
v = ncread(file, 'vo', [1 1 1 1], [Inf Inf 1 1]);

% Eliminar dimensiones unitarias (pasa de 4D a matriz 2D)
u = squeeze(u);
v = squeeze(v);

%%
%Ploteo de variables de corrientes en el dominio correspondiente
% 3. Calcular rapidez (magnitud) y dirección (hacia donde va el flujo)
rapidez = hypot(u, v); % Equivale a sqrt(u.^2 + v.^2)
direccion = mod(atan2d(u, v), 360); % Grados respecto al Norte (0°=N, 90°=E)

%%
% Crear malla de coordenadas (transponer U y V suele ser necesario en NetCDF)
[LON, LAT] = meshgrid(lon, lat);
u_plot = u';
v_plot = v';
rapidez_plot = rapidez';

figure('Color', 'w');

% Mapa de fondo con la rapidez
pcolor(LON, LAT, rapidez_plot);
shading interp; % Suaviza los píxeles
colorbar;
colormap('turbo'); % O 'jet' / 'turbo'
c = colorbar;
c.Label.String = 'Velocidad de corriente (m/s)';
c.Label.FontSize = 14;

hold on;

% Superponer vectores (se usa un paso 'salto' para no saturar el mapa de flechas)
salto = 3; 
quiver(LON(1:salto:end, 1:salto:end), ...
    LAT(1:salto:end, 1:salto:end), ...
    u_plot(1:salto:end, 1:salto:end), ...
    v_plot(1:salto:end, 1:salto:end), ...
    1.5, 'k'); % 1.5 es el factor de escala de las flechas, 'k' es color negro

set(gca, 'Color', [0.1 0.1 0.1]);
set(gcf, "Theme", "light")
fontname(gcf, "Times New Roman")
xlabel('Longitud (°)', FontSize=14);
ylabel('Latitud (°)', FontSize=14);
title('Corrientes Totales Superficiales', FontSize=20);
axis tight;
daspect([1, cosd(mean(lat)), 1]); %Aspecto normal del mapa no achatado
