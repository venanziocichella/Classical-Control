%CH14_FIGURES  Chapter 14 (observability) figures.
%   ch14_highwire_theta, ch14_highwire_phi   linearized highwire artist, u = 0, from
%       x0a = [0.05 0 0 0]' and x0b = [0.05 0.5 0 -0.3]' (x = [theta phi dtheta dphi]):
%       identical body tilt theta(t), different pole angle phi(t)
S = me3600_plotstyle();

Ia = 111.25; c = (75*2/2 + 5*1.5)*9.8; J = 10.4;
A = [0 0 1 0; 0 0 0 1; c/Ia 0 0 0; 0 0 0 0];
t = linspace(0, 1, 501);
x0 = {[0.05; 0; 0; 0], [0.05; 0.5; 0; -0.3]};
col = {S.blue, S.orange}; sty = {'-', '--'}; lab = {'$x_{0,a}$', '$x_{0,b}$'};
figt = me3600_figure(2.9, 2.3); axt = axes(figt);
figp = me3600_figure(2.9, 2.3); axp = axes(figp);
ht = gobjects(1, 2); hp = gobjects(1, 2);
for k = 1:2
    X = cell2mat(arrayfun(@(tt) expm(A*tt)*x0{k}, t, 'UniformOutput', false));
    ht(k) = plot(axt, t, X(1, :), sty{k}, 'Color', col{k});
    hp(k) = plot(axp, t, X(2, :), sty{k}, 'Color', col{k});
end
set(axt, 'XLim', [0 1]); xlabel(axt, 'Time (s)'); ylabel(axt, 'Body tilt $\theta$ (rad)');
legend(ht, lab, 'Location', 'northwest');
set(axp, 'XLim', [0 1], 'YLim', [-0.1 0.6]); xlabel(axp, 'Time (s)'); ylabel(axp, 'Pole angle $\varphi$ (rad)');
legend(hp, lab, 'Location', 'northeast');
me3600_save(figt, 'ch14_highwire_theta');
me3600_save(figp, 'ch14_highwire_phi');
