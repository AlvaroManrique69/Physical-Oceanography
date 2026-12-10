%% HOVMOLLER_COPERNICUS.m
% Diagramas Hovmoller de nivel del mar (zos) a partir de GLO12 (Copernicus Marine)
%   (A) Banda ecuatorial (2S-2N): longitud vs tiempo  -> propagacion de onda Kelvin
%   (B) Franja costera de Peru: latitud vs tiempo     -> propagacion costera hacia el sur
%
% REQUISITOS (una sola vez):
%   1) pip install copernicusmarine        (Python >= 3.9, toolbox v2.x)
%   2) copernicusmarine login              (en terminal; guarda credenciales)
%   3) MATLAB >= R2020a (exportgraphics). No requiere toolboxes adicionales.
%
% NOTA: verificar el dataset-id vigente con:
%   copernicusmarine describe --contains glo_phy_anfc_0.083deg_P1D-m
clear; clc; close all

%% ---------------- PARAMETROS ----------------
cfg.cli       = 'copernicusmarine';   % o ruta completa, p. ej. 'C:\Users\...\Scripts\copernicusmarine.exe'
cfg.datasetID = 'cmems_mod_glo_phy_anfc_0.083deg_P1D-m';
cfg.var       = 'zos';
cfg.t0        = '2026-08-01';
cfg.t1        = '2026-12-01';
cfg.outDir    = fullfile(pwd,'cmems_data');

% (A) Ecuador: se usa 180W-80W (evita cruzar la linea de fecha)
eq.lon = [-180 -80];  eq.lat = [-2 2];
% (B) Costa peruana
co.lon = [-86 -70];   co.lat = [-20 0];
co.npts = 3;                          % puntos costeros promediados (~25 km a 1/12 grados)

cEq = 2.5;                            % m/s, velocidad de fase teorica Kelvin (1er modo baroclinico)
anomalia = true;                      % true: resta la media temporal del periodo en cada punto

%% ---------------- DESCARGA ----------------
if ~exist(cfg.outDir,'dir'), mkdir(cfg.outDir); end
fEq = descargar(cfg, eq.lon, eq.lat, 'zos_ecuador.nc');
fCo = descargar(cfg, co.lon, co.lat, 'zos_costa.nc');

%% ---------------- (A) HOVMOLLER ECUATORIAL ----------------
[lon, lat, t, z] = leer(fEq, cfg.var);               % z: [lon lat time]
H  = squeeze(mean(z, 2, 'omitnan'));                 % [lon time]
if anomalia, H = H - mean(H, 2, 'omitnan'); end
H  = H.' * 100;                                      % [time lon] en cm

fig1 = figure('Color','w','Position',[100 100 900 650]);
pcolor(lon, t, H); shading flat; hold on
contour(lon, t, H, -20:5:20, 'k', 'LineWidth', 0.3);
% Linea de referencia: Kelvin a cEq (parte del extremo W en t0)
dlon_dia = (cEq*86400/1000)/111.19;                  % grados de longitud por dia en el Ecuador
tt = t(1) + days(0:days(t(end)-t(1)));
plot(lon(1) + dlon_dia*days(tt - tt(1)), tt, 'k--', 'LineWidth', 1.5);
xlim([lon(1) lon(end)]); ylim([t(1) t(end)]);
xlabel('Longitud (\circ)'); ylabel('Fecha');
title(sprintf('Hovmöller de zos (%d\\circS-%d\\circN) – GLO12', abs(eq.lat(1)), eq.lat(2)));
cb = colorbar; cb.Label.String = 'zos (cm)';
colormap(divergente(256)); clim_sim(H);
set(gca,'Layer','top','TickDir','out'); box on
exportgraphics(fig1, 'hovmoller_ecuador_zos.png', 'Resolution', 300);

%% ---------------- (B) HOVMOLLER COSTERO ----------------
[lon, lat, t, z] = leer(fCo, cfg.var);               % z: [lon lat time]
nl = numel(lat); nt = numel(t);
Hc = nan(nl, nt);
for j = 1:nl
    ok = find(~isnan(z(:,j,1)));                     % puntos de mar en esa latitud
    if isempty(ok), continue; end
    iC = max(ok);                                    % mas oriental = punto costero
    idx = max(iC-co.npts+1, 1):iC;
    Hc(j,:) = squeeze(mean(z(idx,j,:), 1, 'omitnan'));
end
if anomalia, Hc = Hc - mean(Hc, 2, 'omitnan'); end
Hc = Hc.' * 100;                                     % [time lat] en cm

fig2 = figure('Color','w','Position',[100 100 700 650]);
pcolor(lat, t, Hc); shading flat; hold on
contour(lat, t, Hc, -20:5:20, 'k', 'LineWidth', 0.3);
xlabel('Latitud (\circ)'); ylabel('Fecha');
title('Hovmöller costero de zos (franja litoral) – GLO12');
cb = colorbar; cb.Label.String = 'zos (cm)';
colormap(divergente(256)); clim_sim(Hc);
set(gca,'Layer','top','TickDir','out'); box on
exportgraphics(fig2, 'hovmoller_costa_zos.png', 'Resolution', 300);

%% ================= FUNCIONES LOCALES =================
function f = descargar(cfg, lonr, latr, nombre)
    f = fullfile(cfg.outDir, nombre);
    if exist(f,'file'), fprintf('Usando archivo existente: %s\n', f); return; end
    cmd = sprintf(['%s subset --dataset-id %s --variable %s ' ...
        '--minimum-longitude %g --maximum-longitude %g ' ...
        '--minimum-latitude %g --maximum-latitude %g ' ...
        '--start-datetime %sT00:00:00 --end-datetime %sT00:00:00 ' ...
        '--output-directory "%s" --output-filename %s --overwrite'], ...
        cfg.cli, cfg.datasetID, cfg.var, lonr(1), lonr(2), latr(1), latr(2), ...
        cfg.t0, cfg.t1, cfg.outDir, nombre);
    fprintf('Descargando %s ...\n', nombre);
    [st, out] = system(cmd);
    disp(out)
    if st ~= 0 || ~exist(f,'file')
        error('Fallo la descarga. Revise login, dataset-id y la ruta de la CLI (cfg.cli).');
    end
end

function [lon, lat, t, z] = leer(f, v)
    lon = double(ncread(f,'longitude'));
    lat = double(ncread(f,'latitude'));
    tr  = double(ncread(f,'time'));
    un  = ncreadatt(f,'time','units');
    tok = regexp(un, '(\w+)\s+since\s+(\d{4}-\d{2}-\d{2})', 'tokens', 'once');
    t0  = datetime(tok{2}, 'InputFormat', 'yyyy-MM-dd');
    switch lower(tok{1})
        case 'seconds', t = t0 + seconds(tr);
        case 'minutes', t = t0 + minutes(tr);
        case 'hours',   t = t0 + hours(tr);
        case 'days',    t = t0 + days(tr);
        otherwise, error('Unidad de tiempo no reconocida: %s', tok{1});
    end
    z = squeeze(double(ncread(f, v)));      % [lon lat time]
end

function cmap = divergente(n)
    % Azul - blanco - rojo (sin toolboxes)
    c = [0.02 0.19 0.58; 0.40 0.62 0.85; 1 1 1; 0.95 0.55 0.35; 0.65 0.05 0.10];
    x = linspace(0,1,size(c,1));
    cmap = interp1(x, c, linspace(0,1,n));
end

function clim_sim(A)
    m = max(abs(A(:)), [], 'omitnan');
    if isempty(m) || m==0 || isnan(m), return; end
    caxis([-m m]);
end