clear;
clc;

%% 1. Definir rutas de archivos
sla  = 'C:\Users\Usuario\Documents\MATLAB\OceanografiaFisica\datos\cmems_obs-sl_glo_phy-ssh_nrt_allsat-l4-duacs-0.125deg_P1D_sla_90.88W-68.48W_19.91S-2.01S_2026-11-15-2026-12-01_d85444b830bba6d041ba58d3eff10f5f.nc';
corr = 'C:\Users\Usuario\Documents\MATLAB\OceanografiaFisica\datos\cmems_mod_glo_phy-cur_anfc_0.083deg_P1D-m_uo-vo_90.88W-68.48W_19.91S-2.01S_0.49-5727.92m_2026-11-15-2026-12-01_ed29ba289b3ff04dba75f8579f77bf74.nc';

%% 2. Leer SSH/SLA y calcular corrientes geostróficas (ug, vg)
lon = double(ncread(sla, 'longitude'));
lat = double(ncread(sla, 'latitude'));
idxTiempo = 1;

% Leer SSH/SLA [lon, lat] -> transponer a [lat, lon]
ssh = double(ncread(sla, 'sla', [1 1 idxTiempo], [Inf Inf 1]))';

[LON, LAT] = meshgrid(lon, lat);

g     = 9.81;      % Aceleración de la gravedad (m/s^2)
Omega = 7.2921e-5; % Velocidad angular de la Tierra (rad/s)
R_E   = 6.371e6;   % Radio medio terrestre (m)

f = 2 * Omega * sind(LAT);
latMin = 2.5;
f(abs(LAT) < latMin) = NaN;

dlon_rad = deg2rad(gradient(LON));
dlat_rad = deg2rad(gradient(LAT));

dx = R_E * cosd(LAT) .* dlon_rad;
dy = R_E * dlat_rad;

[dSSH_x, dSSH_y] = gradient(ssh);
dSSH_dx = dSSH_x ./ dx;
dSSH_dy = dSSH_y ./ dy;

ug = -(g ./ f) .* dSSH_dy;
vg =  (g ./ f) .* dSSH_dx;

%% 3. Leer corrientes totales, interpolar a (LON, LAT) y calcular residuo ageostrófico
lonC = double(ncread(corr, 'longitude'));
latC = double(ncread(corr, 'latitude'));
[LON_C, LAT_C] = meshgrid(lonC, latC);

u_tot_raw = squeeze(double(ncread(corr, 'uo', [1 1 1 idxTiempo], [Inf Inf 1 1])))';
v_tot_raw = squeeze(double(ncread(corr, 'vo', [1 1 1 idxTiempo], [Inf Inf 1 1])))';

u_tot = interp2(LON_C, LAT_C, u_tot_raw, LON, LAT, 'linear');
v_tot = interp2(LON_C, LAT_C, v_tot_raw, LON, LAT, 'linear');

% Sin transponer ug ni vg (ambos ya están en [lat, lon])
u_ageo = u_tot - ug;
v_ageo = v_tot - vg;

mag_tot  = hypot(u_tot, v_tot);
mag_geo  = hypot(ug, vg);
mag_ageo = hypot(u_ageo, v_ageo);

%% 4. Visualización comparativa (3 paneles)
figure('Color', 'w', 'Position', [50 100 1400 500]);
paso = 4;
escala = 1.5;

% Panel A: Corrientes Totales
subplot(1, 3, 1);
pcolor(LON, LAT, mag_tot); shading flat; hold on;
quiver(LON(1:paso:end, 1:paso:end), LAT(1:paso:end, 1:paso:end), ...
    u_tot(1:paso:end, 1:paso:end), v_tot(1:paso:end, 1:paso:end), escala, 'k');
title('1. Corriente Total (u_{tot}, v_{tot})');
xlabel('Longitud (°)'); ylabel('Latitud (°)');
clim([0 0.8]); colorbar;
axis tight; daspect([1, cosd(mean(lat)), 1]);

% Panel B: Corrientes Geostróficas
subplot(1, 3, 2);
pcolor(LON, LAT, mag_geo); shading flat; hold on;
quiver(LON(1:paso:end, 1:paso:end), LAT(1:paso:end, 1:paso:end), ...
    ug(1:paso:end, 1:paso:end), vg(1:paso:end, 1:paso:end), escala, 'k');
title('2. Componente Geostrófica (u_g, v_g)');
xlabel('Longitud (°)');
clim([0 0.8]); colorbar;
axis tight; daspect([1, cosd(mean(lat)), 1]);

% Panel C: Residuo Ageostrófico
subplot(1, 3, 3);
pcolor(LON, LAT, mag_ageo); shading flat; hold on;
quiver(LON(1:paso:end, 1:paso:end), LAT(1:paso:end, 1:paso:end), ...
    u_ageo(1:paso:end, 1:paso:end), v_ageo(1:paso:end, 1:paso:end), escala, 'k');
title('3. Residuo Ageostrófico (u_{tot} - u_g)');
xlabel('Longitud (°)');
clim([0 0.5]); colorbar;
axis tight; daspect([1, cosd(mean(lat)), 1]);

colormap(jet);