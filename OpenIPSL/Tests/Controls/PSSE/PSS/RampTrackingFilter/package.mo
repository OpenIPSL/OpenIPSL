within OpenIPSL.Tests.Controls.PSSE.PSS;
package RampTrackingFilter "Tests of the ramp-tracking filter of PSS2A and PSS2B, verified against PSS/E 36.2.1"
  extends Modelica.Icons.ExamplesPackage;
  annotation (Documentation(info="<html>
<p>These tests show the order of the ramp-tracking filter <a href=\"modelica://OpenIPSL.NonElectrical.Continuous.RampTrackingFilter\"><code>RampTrackingFilter</code></a>, used by <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.PSS.PSS2A\"><code>PSS2A</code></a> and <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.PSS.PSS2B\"><code>PSS2B</code></a>, and answer the points raised in <a href=\"https://github.com/OpenIPSL/OpenIPSL/issues/372\">issue #372</a>.</p>

<h4>What the tests show</h4>
<ol>
<li><strong>The order is M&middot;N.</strong> The filter is [(1 + s&middot;T_1) / (1 + s&middot;T_2)<sup>M</sup>]<sup>N</sup> in IEEE Std 421.5 and in PSS/E. PSS/E 36.2.1 moves M&middot;N of the eight states of its filter, and its stabilizer output matches the filter of order M&middot;N. In OpenIPSL 3.1.0 the filter had order M + N; from 2.0.0 to 3.0.1 it had order M + N - 1 (N + 1 for M = 1), which is M&middot;N only for N = 1 and M &gt; 1.</li>
<li><strong>Where the two orders agree.</strong> M&middot;N = M + N only for M = N = 2, and both forms are the same when the filter is bypassed (M = 0 or N = 0). <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.PSS2A_M2N2\"><code>PSS2A_M2N2</code></a>, <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.PSS2B_M2N2\"><code>PSS2B_M2N2</code></a> and <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.PSS2A_Bypass\"><code>PSS2A_Bypass</code></a> are these controls: their results are the same with either order. This is why a test with M = N = 2, or with the filter bypassed, as <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2B\"><code>Tests.Controls.PSSE.PSS.PSS2B</code></a>, cannot show the order.</li>
<li><strong>Where they differ.</strong> For every other M and N the stabilizer output differs, and only order M&middot;N matches PSS/E (table below).</li>
<li><strong>Ramp tracking.</strong> With T_1 = M&middot;T_2 the filter follows a ramp with no steady-state error, which is what the filter is for. <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.FilterRamp\"><code>FilterRamp</code></a> shows it on the block alone: with order M + N, here M = 5 and N = 1, the output lags the ramp by T_2 times its slope. The test stops with an error if the tracking error exceeds 1e-3 while the ramp is steady.</li>
<li><strong>How the order came to be M + N.</strong> Blocks in series commute, so placing the lead-lags before the lags changes nothing. What changed the order was the M-th lag: the version of 2020 (OpenIPSL 2.0.0 to 3.0.1) left it unconnected, and the update of 2024, Listing 1 of <a href=\"modelica://OpenIPSL.UsersGuide.References\">[Laera2022]</a> (OpenIPSL 3.1.0), connected it in series.</li>
<li><strong>Why the library test did not show it.</strong> In <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A\"><code>Tests.Controls.PSSE.PSS.PSS2A</code></a> the stabilizer barely acts on the machine: the order moves its field voltage by at most 1.3e-3 pu, just after the fault. The stabilizer output itself shows the difference, so the tests here compare it.</li>
</ol>

<h4>The tests</h4>
<p>The PSS2A tests are <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A\"><code>Tests.Controls.PSSE.PSS.PSS2A</code></a> with T_w1 = 5 s (PSS/E 36.2.1 does not accept T_w1 = 0) and the M and N in their name. The PSS2B tests are <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2B\"><code>Tests.Controls.PSSE.PSS.PSS2B</code></a> with T_8 = 0.5 s, T_9 = 0.1 s and the M and N in their name. All run on <a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIB\"><code>Tests.BaseClasses.SMIB</code></a>, with its fault at 2 s cleared at 2.15 s.</p>
<p>Each was compared with the same case in PSS/E 36.2.1 (PSS/E step 0.25 ms, channels every 1 ms; Dymola 2026x Refresh 1, Dassl, tolerance 1e-8, output every 1 ms). The table gives the rms error of the stabilizer output VOTHSG against PSS/E over the 10 s, in pu, with the filter of order M&middot;N and with the order M + N of OpenIPSL 3.1.0. It is taken at Dymola's result points (the 1 ms grid and the event instants; at an instant stored twice, the last row), with PSS/E interpolated linearly to them on its integration time (at a time PSS/E stores twice, its last sample). On the 1 ms grid alone the numbers differ slightly (PSS2B_M2N4: 2.93e-4 instead of 3.23e-4).</p>
<table cellspacing=\"1\" cellpadding=\"2\" border=\"1\">
<tr><th>Test</th><th>M</th><th>N</th><th>Order M&middot;N / M + N</th><th>rms error, order M&middot;N</th><th>rms error, order M + N</th><th>PSS/E case</th></tr>
<tr><td><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.PSS2A_M5N1\"><code>PSS2A_M5N1</code></a></td><td>5</td><td>1</td><td>5 / 6</td><td>9.21e-5</td><td>1.61e-3</td><td><code>ut_pss2a_m5n1</code></td></tr>
<tr><td><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.PSS2A_M4N2\"><code>PSS2A_M4N2</code></a></td><td>4</td><td>2</td><td>8 / 6</td><td>9.14e-5</td><td>3.09e-3</td><td><code>ut_pss2a_m4n2</code></td></tr>
<tr><td><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.PSS2A_M3N1\"><code>PSS2A_M3N1</code></a></td><td>3</td><td>1</td><td>3 / 4</td><td>9.19e-5</td><td>2.34e-3</td><td><code>ut_pss2a_m3n1</code></td></tr>
<tr><td><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.PSS2A_M1N2\"><code>PSS2A_M1N2</code></a></td><td>1</td><td>2</td><td>2 / 3</td><td>3.04e-4</td><td>4.85e-3</td><td><code>ut_pss2a_m1n2</code></td></tr>
<tr><td><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.PSS2A_M2N2\"><code>PSS2A_M2N2</code></a></td><td>2</td><td>2</td><td>4 / 4</td><td>9.19e-5</td><td>9.19e-5</td><td><code>ut_pss2a_m2n2</code></td></tr>
<tr><td><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.PSS2A_Bypass\"><code>PSS2A_Bypass</code></a></td><td>0</td><td>0</td><td>bypassed</td><td colspan=\"2\">the same with either order</td><td><code>ut_pss2a_bypass</code></td></tr>
<tr><td><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.PSS2B_M5N1\"><code>PSS2B_M5N1</code></a></td><td>5</td><td>1</td><td>5 / 6</td><td>1.87e-4</td><td>7.75e-3</td><td><code>ut_pss2b_m5n1</code></td></tr>
<tr><td><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.PSS2B_M2N4\"><code>PSS2B_M2N4</code></a></td><td>2</td><td>4</td><td>8 / 6</td><td>3.23e-4</td><td>7.83e-2</td><td><code>ut_pss2b_m2n4</code></td></tr>
<tr><td><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.PSS2B_M2N2\"><code>PSS2B_M2N2</code></a></td><td>2</td><td>2</td><td>4 / 4</td><td>1.62e-4</td><td>1.62e-4</td><td><code>ut_pss2b_m2n2</code></td></tr>
</table>
<p>PSS/E computes in single precision; differences of about 1e-4 pu in the stabilizer output are within the spread of this comparison.</p>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr>
<td><p>Reference</p></td>
<td><p>PSS&reg;E Manual</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td><p>2026-12-25</p></td>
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
<li>2026-12-25: first version, with the order M&middot;N of the filter (<a href=\"https://github.com/OpenIPSL/OpenIPSL/issues/372\">issue #372</a>).</li>
</ul>
</html>"));
end RampTrackingFilter;
