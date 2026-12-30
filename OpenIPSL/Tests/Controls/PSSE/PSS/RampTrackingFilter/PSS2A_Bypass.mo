within OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter;
model PSS2A_Bypass "PSS2A with M = N = 0: the filter bypassed (control)"
  extends OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A(pSS2A(T_w1=5, M=0, N=0));
  annotation (experiment(StopTime=10, Interval=0.001, Tolerance=1e-08), Documentation(info="<html>
<p>With M = 0 or N = 0 the filter is bypassed and its output is its input, in both forms; the result is the same with either order (PSS/E case <code>ut_pss2a_bypass</code>). <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2B\"><code>Tests.Controls.PSSE.PSS.PSS2B</code></a> bypasses the filter too.</p>
<p>The test is <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A\"><code>Tests.Controls.PSSE.PSS.PSS2A</code></a> with the values in its name; <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter\"><code>RampTrackingFilter</code></a> explains what the tests show and compares them all.</p>
</html>"));
end PSS2A_Bypass;
