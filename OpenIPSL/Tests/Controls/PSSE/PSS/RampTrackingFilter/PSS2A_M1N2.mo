within OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter;
model PSS2A_M1N2 "PSS2A with M = 1, N = 2: order 2, 3 in OpenIPSL 3.1.0"
  extends OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A(pSS2A(T_w1=5, M=1, N=2));
  annotation (experiment(StopTime=10, Interval=0.001, Tolerance=1e-08), Documentation(info="<html>
<p>With M = 1 each of the N sections is one lead-lag, and the filter has order N = 2; in OpenIPSL 3.1.0 and earlier it had order 3. Against PSS/E 36.2.1 (case <code>ut_pss2a_m1n2</code>) the rms error of VOTHSG is 2.97e-4 pu with order 2 and 4.86e-3 pu with order 3.</p>
<p>The test is <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A\"><code>Tests.Controls.PSSE.PSS.PSS2A</code></a> with the values in its name; <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter\"><code>RampTrackingFilter</code></a> explains what the tests show and compares them all.</p>
</html>"));
end PSS2A_M1N2;
