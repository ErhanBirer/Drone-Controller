% Manuel referans degerleri
x_ref_val = 1;
y_ref_val = 1;
z_ref_val = 0.5;

% Kutle degisim zamanlari ve aralik kutleleri
mass_t   = [2.0, 5.0];          % Degisim anlari [s]
mass_val = [1.2, 1.5, 0.8];     % [0-2), [2-5), [5+) araliklarindaki kutleler [kg]

% Gerceklesen verileri guvenli sekilde vektorlere cevir
t_x = out.x.Time(:); x = squeeze(out.x.Data); x = x(:);
t_y = out.y.Time(:); y = squeeze(out.y.Data); y = y(:);
t_z = out.z.Time(:); z = squeeze(out.z.Data); z = z(:);
t_end = max([t_x(end), t_y(end), t_z(end)]);

fig = figure('Name', 'Konum Takibi (X, Y, Z)', 'Color', 'w', ...
    'Units', 'pixels', 'Position', [100, 100, 1000, 720]);

% Acik tema zorlamasi (karanlik tema kalintilarini temizler)
try
    theme(fig, 'light');
catch
end

c_actual = [0.05 0.35 0.78];   % Mavi (gerceklesen)
c_ref    = [0.88 0.12 0.12];   % Kirmizi (referans)
c_mass   = [0.30 0.30 0.30];   % Koyu gri (kutle degisim cizgisi ve etiketi)

ax = gobjects(3, 1);

% --- X Ekseni ---
ax(1) = subplot(3, 1, 1);
plot(ax(1), t_x, x, '-', 'Color', c_actual, 'LineWidth', 2.2, 'DisplayName', 'x');
hold(ax(1), 'on');
yline(ax(1), x_ref_val, '--', 'Color', c_ref, 'LineWidth', 2.0, 'DisplayName', 'x_{ref} = 1');
ylabel(ax(1), 'x (m)');
title(ax(1), 'X Ekseni Takibi');
legend(ax(1), 'Location', 'southeast');

% --- Y Ekseni ---
ax(2) = subplot(3, 1, 2);
plot(ax(2), t_y, y, '-', 'Color', c_actual, 'LineWidth', 2.2, 'DisplayName', 'y');
hold(ax(2), 'on');
yline(ax(2), y_ref_val, '--', 'Color', c_ref, 'LineWidth', 2.0, 'DisplayName', 'y_{ref} = 1');
ylabel(ax(2), 'y (m)');
title(ax(2), 'Y Ekseni Takibi');
legend(ax(2), 'Location', 'southeast');

% --- Z Ekseni ---
ax(3) = subplot(3, 1, 3);
plot(ax(3), t_z, z, '-', 'Color', c_actual, 'LineWidth', 2.2, 'DisplayName', 'z');
hold(ax(3), 'on');
yline(ax(3), z_ref_val, '--', 'Color', c_ref, 'LineWidth', 2.0, 'DisplayName', 'z_{ref} = 0.5');
xlabel(ax(3), 'Zaman (s)');
ylabel(ax(3), 'z (m)');
title(ax(3), 'Z Ekseni Takibi');
legend(ax(3), 'Location', 'southeast');

% Ortak eksen bicimlendirme ve kutle degisim cizgileri
t_bounds = [0, mass_t, t_end];

for k = 1:3
    grid(ax(k), 'on');
    set(ax(k), 'Color', 'w', ...
        'XColor', [0.15 0.15 0.15], ...
        'YColor', [0.15 0.15 0.15], ...
        'GridColor', [0.75 0.75 0.75], ...
        'GridAlpha', 0.45, ...
        'LineWidth', 0.9, ...
        'FontSize', 10.5, ...
        'Box', 'off');

    % Ust etiketler icin biraz daha bosluk birak
    yl = ylim(ax(k));
    span = max(diff(yl), 1e-3);
    yl_new = [yl(1) - 0.08*span, yl(2) + 0.18*span];
    ylim(ax(k), yl_new);
    y_lbl = yl_new(2) - 0.03*span;

    % Kutle degisim anlarina dikey cizgiler (legend'i kirletmez)
    for i = 1:numel(mass_t)
        if mass_t(i) < t_end
            xline(ax(k), mass_t(i), '-.', ...
                'Color', c_mass, ...
                'LineWidth', 1.4, ...
                'HandleVisibility', 'off');
        end
    end

    % Her aralik icin o anki kutle degerini ustte yaz
    for i = 1:numel(mass_val)
        t_start = t_bounds(i);
        t_stop  = min(t_bounds(i + 1), t_end);
        if t_start >= t_end
            break;
        end
        if i < numel(mass_val)
            tx = 0.5 * (t_start + t_stop);
            ha = 'center';
        else
            tx = t_start + 0.015 * t_end;
            ha = 'left';
        end
        text(ax(k), tx, y_lbl, sprintf('%.1f kg', mass_val(i)), ...
            'HorizontalAlignment', ha, ...
            'VerticalAlignment', 'top', ...
            'FontSize', 9.5, ...
            'FontWeight', 'bold', ...
            'Color', c_mass, ...
            'BackgroundColor', 'w', ...
            'Margin', 1.5);
    end
end

linkaxes(ax, 'x');
xlim(ax(1), [0, t_end]);