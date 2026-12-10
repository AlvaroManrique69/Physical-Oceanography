clear;
clc;

%% 1. Definir rutas de ambos archivos NetCDF4, tambien se pueden jalar de otras variables usadas.
% carpeta = 'ruta/a/tu/carpeta';
% rutaTemp = fullfile(carpeta, 'archivo_temperatura.nc');
% rutaCorr = fullfile(carpeta, 'archivo_corrientes.nc');

%% 2. Configurar nombres de variables (ajusta según tu ncdisp)
% Archivo de Temperatura
varTemp = 'thetao';
varLonT = 'longitude';
varLatT = 'latitude';

% Archivo de Corrientes
varU    = 'uo';        % Componente zonal (este-oeste)
varV    = 'vo';        % Componente meridional (norte-sur)
varLonC = 'longitude';
varLatC = 'latitude';

idxTiempo = 1;
idxProf   = 1;

%% 3. Leer temperatura (superficie y primer paso de tiempo)
lonT = double(ncread(datos, varLonT));
latT = double(ncread(datos, varLatT));
dimsT = numel(ncinfo(datos, varTemp).Dimensions);

if dimsT == 4
    temp = double(ncread(datos, varTemp, [1 1 idxProf idxTiempo], [Inf Inf 1 1]));
elseif dimsT == 3
    temp = double(ncread(datos, varTemp, [1 1 idxTiempo], [Inf Inf 1]));
else
    temp = double(ncread(datos, varTemp));
end

% Convertir Kelvin a Celsius si aplica
try
    if contains(lower(ncreadatt(datos, varTemp, 'units')), 'k')
        temp = temp - 273.15;
    end
catch
end

%% 4. Leer componentes de corrientes u y v
lonC = double(ncread(file, varLonC));
latC = double(ncread(file, varLatC));
dimsC = numel(ncinfo(file, varU).Dimensions);

if dimsC == 4
    u = double(ncread(file, varU, [1 1 idxProf idxTiempo], [Inf Inf 1 1]));
    v = double(ncread(file, varV, [1 1 idxProf idxTiempo], [Inf Inf 1 1]));
elseif dimsC == 3
    u = double(ncread(file, varU, [1 1 idxTiempo], [Inf Inf 1]));
    v = double(ncread(file, varV, [1 1 idxTiempo], [Inf Inf 1]));
else
    u = double(ncread(file, varU));
    v = double(ncread(file, varV));
end

%% 5. Preparar mallas 2D y transponer matrices [lon, lat] -> [lat, lon]
if isvector(lonT) && isvector(latT)
    [LON_T, LAT_T] = meshgrid(lonT, latT);
    Z = temp';
else
    LON_T = lonT; LAT_T = latT; Z = temp;
end

if isvector(lonC) && isvector(latC)
    [LON_C, LAT_C] = meshgrid(lonC, latC);
    U = u';
    V = v';
else
    LON_C = lonC; LAT_C = latC; U = u; V = v;
end

%% 6. Graficar temperatura, isotermas y vectores quiver
figure('Color', 'w', 'Position', [100 100 900 650]);

% Capa 1: Campo continuo de temperatura
contourf(LON_T, LAT_T, Z, 50, 'LineStyle', 'none');
hold on;

% Capa 2: Isotermas
niveles = floor(min(Z(:), [], 'omitnan')):1:ceil(max(Z(:), [], 'omitnan'));
[C, h] = contour(LON_T, LAT_T, Z, niveles, 'LineColor', [0.25 0.25 0.25], 'LineWidth', 0.7);
clabel(C, h, 'FontSize', 8, 'Color', [0.2 0.2 0.2], 'LabelSpacing', 300);

% Capa 3: Vectores de corrientes submuestreados (quiver)
paso = 3;   % Dibuja 1 de cada 3 nodos (aumenta este número si hay demasiadas flechas)
escala = 1.5; % Factor de escala visual de las flechas (0 desactiva el autoescalado)

quiver(LON_C(1:paso:end, 1:paso:end), ...
       LAT_C(1:paso:end, 1:paso:end), ...
       U(1:paso:end, 1:paso:end), ...
       V(1:paso:end, 1:paso:end), ...
       escala, 'k', 'LineWidth', 0.9, 'MaxHeadSize', 0.5);

% Estética y barra de color
colormap(turbo);
cb = colorbar;
cb.Label.String = 'Temperatura (°C)';
cb.Label.FontSize = 11;
set(gcf, "Theme", "light")
fontname(gcf, "Times New Roman")
% hAxes = findobj(gcf,"Type","axes"); %Color negro de fondo
% hAxes.Color = [0,0,0];
set(gca, 'Color', [0.1 0.1 0.1]);
xlabel('Longitud (°)');
ylabel('Latitud (°)');
title('TSM y Corrientes Superficiales', 'FontSize', 18);
axis equal tight;
grid on;
box on;
hold off;