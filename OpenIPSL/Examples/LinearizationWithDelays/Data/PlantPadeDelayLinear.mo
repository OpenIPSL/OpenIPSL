within OpenIPSL.Examples.LinearizationWithDelays.Data;
record PlantPadeDelayLinear "Linear model of PlantPadeDelay at its operating point (power flow, t = 0)"
  extends LinearModel(
    nx=22,
    nu=1,
    ny=3,
    A={{0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.17692957795384479, 0.0, -0.022737037212881124, -0.05000000413701855, -0.17692957782133434, 0.02439247013416643, -0.047713475140869356, -0.059641843920131776, 0.1219623509469778, 0.0, 0.12500000000919298, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 314.1592653589793, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {-0.21512058782241072, 0.0, 0.11644135143065258, 0.0, 0.2151205880088024, -3.400319103163032, -0.2886485252682118, -0.36081065664096185, 1.3019759114747804, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.07570152907446895, 0.0, 0.12308710142363241, 0.0, -0.07570152781989427, -0.017177029611352455, -1.0730892429194403, 0.45030511301370796, -0.08588514736465949, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {2.762082782094872, 0.0, 4.4910158640668305, 0.0, -2.7620827703347786, -0.04288060181268719, 17.74672901861023, -22.816588727406614, -0.21440300583342656, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {-5.782441396914907, 0.0, 3.129943526848859, 0.0, 5.7824414055665665, 8.811652736634336, 0.05297499156160052, 0.06621873986831196, -15.941736327415484, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, -3.3500000168329436, 0.0, 0.0, 0.0, 0.0, 0.0, -0.33499999998494084, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.33499999998494084, 0.0, 3.3500000168329436, 0.0},
        {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, -10.000000000735438, 14.999999998138728, 0.0, 0.0, -39.999999978945766, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, -20.000000100495186, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, -1.9999999999100946, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.9999999999100946, 0.0, 20.000000100495186, 0.0},
        {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.266666666646766, -0.3333333333183491, 0.066666666632017, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.19999999999100948, 0.0, -0.19999999999100954, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 8.999999998883236, 0.0, 0.0, -12.000000104706032, -5.999999999887537, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 8.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 10.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, -10.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, -100000.00050247592, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, -9999.999999550473, 9999.999999550473, 0.0, 100000.00050247592, 0.0},
        {0.0, 0.0, 0.0, -2.0000000100495186, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.0000000100495186, 0.0},
        {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {-1.4154366209511198, 0.0, 0.18189629764847703, 0.0, 1.4154366224606334, -0.1951397608165875, 0.38170780106995394, 0.47713475130167216, -0.9756988077220582, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, -1.0000000000735438}},
    B={{0.0},
        {0.0},
        {0.0},
        {-0.05241162365221541},
        {0.0},
        {0.06288073236707499},
        {-0.023687585226639385},
        {-0.8642771220923606},
        {1.6902340638225155},
        {0.0},
        {0.0},
        {0.0},
        {0.0},
        {0.0},
        {0.0},
        {0.0},
        {0.0},
        {0.0},
        {0.0},
        {0.0},
        {0.0},
        {0.4192928781954208}},
    C={{0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0000000000735438, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
        {-1.4154366209511198, 0.0, 0.18189629764847703, 0.0, 1.4154366224606334, -0.1951397608165875, 0.38170780106995394, 0.47713475130167216, -0.9756988077220582, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0}},
    D={{0.0},
        {0.0},
        {0.4192928781954208}},
    xNames={"gENCLS.delta", "gENCLS.omega", "gENCLS.eq", "gENROU.w", "gENROU.delta", "gENROU.Epd", "gENROU.Epq", "gENROU.PSIkd", "gENROU.PSIkq", "gGOV1.gGOV1_Temp.s6.integrator.y", "gGOV1.gGOV1_Turb.s4.TF.x_scaled[1]", "gGOV1.gGOV1_Turb.s3.y", "gGOV1.gGOV1_Turb.s5.state", "gGOV1.gGOV1_Turb.s9.TF.x_scaled[1]", "gGOV1.gGOV1_Turb.padeDelay.x[1]", "gGOV1.gGOV1_Turb.padeDelay.x[2]", "gGOV1.gGOV1_Accel.s8.x", "gGOV1.gGOV1_Accel.fsrLag.y", "gGOV1.gGOV1_Power.s2.integrator.y", "gGOV1.gGOV1_Power.s1.x", "gGOV1.gGOV1_Power.s7.y", "gGOV1.gGOV1_Power.s0.state"},
    uNames={"dP"},
    yNames={"SPEED", "PMECH", "PELEC"});
  annotation (Documentation(info="<html>
<p>
The linearization of <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay\">PlantPadeDelay</a>
at its initial operating point, input <code>dP</code>, outputs <code>SPEED</code>, <code>PMECH</code> and
<code>PELEC</code>: 22 states, 2 of them the Pade approximation of the transport lag <code>Teng = 0.5</code> s.
</p>
<p>
Obtained with Dymola 2026x Refresh 1 (<code>linearizeModel</code>, see
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme.Dymola\">Readme.Dymola</a>);
OpenModelica 1.27.1 (<code>linearize</code>) gives the same eigenvalues to five significant digits, and System Modeler 15.0
(<code>SystemModelLinearize</code>, numeric method, off the edge of the governor's deadband) the same matrices within 2.3e-6, except the entries of the lag of the acceleration
limiter, up to 1e5 in size, which agree within 5e-9 of their value.
The record is stored so that
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.LinearVsNonlinear\">LinearVsNonlinear</a> runs in
every tool; regenerate it after changing the plant (the Readme says how).
</p>
<p>Eigenvalues of <code>A</code> other than zero (six are zero, three of them those of the states of the infinite bus, whose rows of <code>A</code> are zero):</p>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr><th>Real part (1/s)</th><th>Imaginary part (rad/s)</th><th>Frequency (Hz)</th><th>Damping ratio</th></tr>
<tr><td>-0.7945</td><td>&plusmn;6.1637</td><td>0.981</td><td>0.128</td></tr>
<tr><td>-5.0598</td><td>&plusmn;5.1785</td><td>0.824</td><td>0.699</td></tr>
<tr><td>-0.2000, -0.3333, -0.3350, -0.4510, -1.0000, -1.5482, -2.4001, -10.0000, -11.9845, -16.0968, -23.0927, -10000</td><td>0</td><td>-</td><td>1</td></tr>
</table>
<p>
The eigenvalue -10000 1/s is the lag of the acceleration limiter of GGOV1, whose time constant is its <code>DELT</code> (0.1 ms in this plant). It is far faster than the other modes and leaves them unchanged.
</p>
<p>
The pair at 0.824 Hz exists only with the Pade states: the same plant without a transport lag (<code>Teng = 0</code>) has
20 states and no such pair, and its electromechanical mode is at 1.075 Hz with a damping ratio of 0.091 (Dymola).
</p>
</html>"));
end PlantPadeDelayLinear;
