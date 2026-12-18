within OpenIPSL.Examples.Microgrids.UniversityCampus.CampusA;
package GUnitTest "Tests of the generation units of campus A on a single-machine infinite-bus network"
  extends Modelica.Icons.ExamplesPackage;

  annotation (Documentation(info="<html>
<p>Each test connects one generation unit of campus A, with its machine, its excitation system and, in <code>CTG1</code>
and <code>STG1</code>, its voltage compensator, to the network of
<a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIB\">OpenIPSL.Tests.BaseClasses.SMIB</a>: a fault at bus
<code>FAULT</code> from 2 s to 2.15 s, constant mechanical power and no stabilizer. The power flow of each test is in
<code>PfDataSMIB</code>.</p>
<p>The tests run in OpenModelica 1.27.1 with its default settings. The settings in
<a href=\"modelica://OpenIPSL.Examples.Microgrids.UniversityCampus.CampusA.OpenModelicaInstructions\">OpenModelicaInstructions</a>
are for <code>CampusGridA</code>; with them, <code>CTG2</code>, <code>STG1</code> and <code>STG2</code> stop at the start.</p>
</html>"));
end GUnitTest;
