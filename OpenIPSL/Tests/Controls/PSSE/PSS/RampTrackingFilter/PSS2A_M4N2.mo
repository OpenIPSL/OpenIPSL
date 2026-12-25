within OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter;
model PSS2A_M4N2 "PSS2A with M = 4, N = 2: order 8, 6 in OpenIPSL 3.1.0"
  extends OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A(pSS2A(T_w1=5, M=4, N=2));
  annotation (experiment(StopTime=10, Interval=0.001, Tolerance=1e-08), Documentation(info="<html>
<p>M = 4, N = 2 uses all eight states of the filter. The filter has order 8; in OpenIPSL 3.1.0 and earlier it had order 6, lower than the standard. Against PSS/E 36.2.1 (case <code>ut_pss2a_m4n2</code>) the rms error of VOTHSG is 1.07e-4 pu with order 8 and 3.14e-3 pu with order 6.</p>
<p>The test is <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A\"><code>Tests.Controls.PSSE.PSS.PSS2A</code></a> with the values in its name; <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter\"><code>RampTrackingFilter</code></a> explains what the tests show and compares them all.</p>
</html>"));
end PSS2A_M4N2;
