within OpenIPSL.NonElectrical.Continuous;
model RampTrackingFilter "Ramp-tracking filter"
  extends Modelica.Blocks.Interfaces.SISO;
  import Modelica.Blocks.Continuous;
  parameter Real T_1 "Lead time constant";
  parameter Real T_2 "Lag time constant";
  parameter Integer M = 5 ">=0, M*N<=8";
  parameter Integer N = 1 ">=0, M*N<=8";
  parameter Real y_start = 0 "Output start value of the stages; used only if their initType is changed to InitialOutput (the filter starts in steady state, y = u)";
  final parameter Boolean bypass = M == 0 or N == 0 "True when M = 0 or N = 0: the filter is bypassed" annotation(Evaluate = true);
  Continuous.TransferFunction TF1[nLag](each b={1}, each a={T_2,1}, each y_start=y_start, each initType=Modelica.Blocks.Types.Init.SteadyState) if not bypass "Lags 1/(1+s*T_2), N*(M-1) of them";
  Continuous.TransferFunction TF2[N](each b={T_1,1}, each a={T_2,1}, each y_start=y_start, each initType=Modelica.Blocks.Types.Init.SteadyState) if not bypass "Lead-lags (1+s*T_1)/(1+s*T_2), N of them";
protected
  final parameter Integer nLag = if bypass then 0 else N*(M - 1) "Number of lags 1/(1+s*T_2) after the N lead-lags, so that the denominator has order M*N" annotation(Evaluate = true);
equation
  if bypass then
    u = y;
  else
    connect(u, TF2[1].u);
    for i in 1:N-1 loop
      connect(TF2[i].y, TF2[i+1].u);
    end for;
    if nLag == 0 then
      connect(TF2[N].y, y);
    else
      connect(TF2[N].y, TF1[1].u);
      for i in 1:nLag-1 loop
        connect(TF1[i].y, TF1[i+1].u);
      end for;
      connect(TF1[nLag].y, y);
    end if;
  end if;
  annotation (
    Icon( graphics={Rectangle(extent={{-100,100},{100,-100}},
          lineColor={0,0,0}),
        Line(points={{-82,62},{-82,-86}}, color={192,192,192}),
        Polygon(
          points={{-82,84},{-90,62},{-74,62},{-82,84}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Line(points={{-92,-76},{80,-76}}, color={192,192,192}),
        Polygon(
          points={{88,-76},{66,-68},{66,-84},{88,-76}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Line(points={{-82,-76},{-38,-76},{16,4}},
          thickness=1,
          color={238,46,47},
          smooth=Smooth.Bezier),
        Line(points={{100,72},{62,72},{16,4}},
          thickness=1,
          color={238,46,47},
          smooth=Smooth.Bezier),
        Line(
          points={{-82,-76},{-42,-76}},
          color={28,108,200},
          thickness=1,
          pattern=LinePattern.Dash),
        Line(
          points={{-42,-76},{58,72}},
          color={28,108,200},
          thickness=1,
          pattern=LinePattern.Dash),
        Line(
          points={{58,72},{98,72}},
          color={28,108,200},
          thickness=1,
          pattern=LinePattern.Dash),
        Text(
          extent={{-74,28},{78,-28}},
          textColor={0,0,248},
          textString="RTF")}),
    Documentation(revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\"><tr>
<td><p>Reference</p></td>
<td><p>PSS&reg;E Manual</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td><p>2026-12-23</p></td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p>Luigi Vanfretti <a href=\"https://github.com/lvanfretti\">@lvanfretti</a></p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
<p>Revisions:</p>
<ul>
<li>2026-12-23: denominator of order M&middot;N, as in IEEE Std 421.5 and PSS/E: N lead-lags followed by N&middot;(M - 1) lags, instead of N lead-lags followed by M lags (<a href=\"https://github.com/OpenIPSL/OpenIPSL/issues/372\">issue #372</a>); verified against PSS/E 36.2.1; a figure of its response to a ramp. The lags and lead-lags start in steady state (<code>initType = SteadyState</code>), so that OpenModelica initializes models that use the block: an active filter starts at y = u (before, its stages had no initial equation, and Dymola and OpenModelica started them at zero); <code>y_start</code> acts only if the stages are switched to <code>InitialOutput</code>, and did not act before either. In PSS2A and PSS2B the input is zero at the start, and their results are unchanged.</li>
<li>2025-10-22: Documentation of the implementation (<a href=\"https://github.com/OpenIPSL/OpenIPSL/pull/374\">#374</a>).</li>
<li>2024-08-15: the M-th lag connected in series, a denominator of order M + N (OpenIPSL 3.1.0), as in Listing 1 of <a href=\"modelica://OpenIPSL.UsersGuide.References\">[Laera2022]</a>.</li>
<li>2020-04-25: reimplemented as N lead-lags followed by M - 1 lags, the M-th lag left unconnected: order M + N - 1 (N + 1 for M = 1), which is M&middot;N for N = 1 and M &gt; 1 (OpenIPSL 2.0.0 to 3.0.1).</li>
<li>Earlier versions: <a href=\"https://github.com/GiuseppeLaera\">@GiuseppeLaera</a>.</li>
</ul>
</html>", info="<html>

<p>This block is used by the <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.PSS.PSS2A\"><code>PSS2A</code></a> and <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.PSS.PSS2B\"><code>PSS2B</code></a> models under <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.PSS\"><code>OpenIPSL.Electrical.Controls.PSSE.PSS</code></a>. Its transfer function is</p>
<blockquote><p>G(s) = [(1 + s&middot;T_1) / (1 + s&middot;T_2)<sup>M</sup>]<sup>N</sup>,</p></blockquote>
<p>as in IEEE Std 421.5 and in PSS/E&apos;s block diagrams of PSS2A and PSS2B: a denominator of order M&middot;N, with M&middot;N &le; 8. M = 0 or N = 0 bypasses the filter (y = u). It is built as N lead-lags (1 + s&middot;T_1)/(1 + s&middot;T_2) followed by N&middot;(M - 1) lags 1/(1 + s&middot;T_2).</p>

<p>In OpenIPSL 3.1.0 the block had N lead-lags followed by M lags, a denominator of order M + N; the two agree only for M = N = 2 and for the bypass. From 2.0.0 to 3.0.1 it had N lead-lags followed by M - 1 lags, order M + N - 1 (N + 1 for M = 1), which agrees with M&middot;N only for N = 1 and M &gt; 1. This was pointed out in <a href=\"https://github.com/OpenIPSL/OpenIPSL/issues/372\">issue #372</a>. The order M&middot;N was verified against PSS/E 36.2.1 on the SMIB test of <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A\"><code>OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A</code></a> (with T_w1 = 5 s, the input signals of the unit&apos;s own machine) for (M, N) = (5, 1), (3, 1), (2, 2), (4, 2) and (1, 2): PSS/E moves M&middot;N of its eight filter states, and PSS2A replayed on PSS/E&apos;s own speed and electrical power gives PSS/E&apos;s output VOTHSG to 1.3e-4 to 2.6e-4 pu rms with order M&middot;N, against 1.6e-3 to 4.8e-3 pu with order M + N, in the four cases where the two orders differ; for (2, 2), where they agree, both give 1.3e-4 pu. The PSS/E v.33 output of the same test used in <a href=\"modelica://OpenIPSL.UsersGuide.References\">[Laera2022]</a> agrees as well: 1.6e-4 pu rms with order M&middot;N, 1.7e-3 pu with order M + N. The test of <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.PSS.PSS2B\"><code>PSS2B</code></a>, with the filter in use, agrees too (see the Documentation of <code>PSS2B</code>).</p>

<p>The filter is named for its response to a ramp: for M &gt; 0 and N &gt; 0, with T_1 = M&middot;T_2 its output follows a ramp with no error in steady state, the error being N&middot;(M&middot;T_2 - T_1) times the slope of the ramp. When the filter is bypassed (M = 0 or N = 0), y = u and the error is zero. With order M + N, N = 1 and T_1 = M&middot;T_2 it is T_2 times the slope instead. The figure shows the filter with M = 5, N = 1, T_1 = 0.5 s and T_2 = 0.1 s on a ramp of slope 0.5 per second: order M&middot;N follows the ramp, while order M + N (OpenIPSL 3.1.0) lags it by 0.05.</p>
<p><img src=\"modelica://OpenIPSL/Resources/images/RampTrackingFilter/RampTrackingFilter_ramp.png\" alt=\"Response of the ramp-tracking filter to a ramp, order M*N and order M + N\"/></p>

<p><a href=\"modelica://OpenIPSL.UsersGuide.References\">[Laera2022]</a> describes how the block was matched to PSS/E v.33 by comparing trajectories; its Listing 1 is the block of OpenIPSL 3.1.0. Placing the lead-lags before the lags does not change a transfer function made of blocks in series; what changed the order was the M-th lag, which the version of 2020 left unconnected and Listing 1 connects in series. For M = 5 and N = 1, the case of that comparison, this took the order from 5, the order M&middot;N that the v.33 output fits (above), to 6.</p>
<p>The tests in <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter\"><code>OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter</code></a> show these points one by one: nine stabilizer tests, each compared with PSS/E 36.2.1, and <code>FilterRamp</code>, the block alone on a ramp, a regression check that stops with an error if the filter does not follow the ramp.</p>

</html>"));
end RampTrackingFilter;
