within OpenIPSL.UsersGuide;
model Testing "Testing and Verification"
  extends Modelica.Icons.Information;

  annotation(DocumentationClass=true, Documentation(info="<html>
<h4>Continuous Integration</h4>
<p>The <strong><code>OpenIPSL</code></strong> repository uses <a href=\"https://github.com/features/actions\">GitHub Actions</a>
for <strong>Continuous Integration</strong> services to the repository.
In the current implementation, Modelica syntax and HTML documentation checking for all classes in the OpenIPSL is implemented</p>

<h4>Regression Testing</h4>
<p>These tests are used to ensure the validation status of models that are based on PSSE implementations.
The models undergo simulations with different events such as faults, reference changes and load variations.
The main idea is to try to capture different responses from the model being verified. If a model has a very small error if compared to PSSE base result for that simulation, it passes a test.
A model is considered to be verified if it passes all tests. Models that pass the verification procedure against PSSE have a green dashed line around them (<a href=\"modelica://OpenIPSL.Icons.VerifiedModel\">Icons.VerifiedModel</a>).</p>

<p>The regression testing is done separately in different Modelica-compliant tools (<a href=\"https://www.openmodelica.org/\">OpenModelica</a> and <a href=\"http://www.3ds.com/products-services/catia/products/dymola\">Dymola</a>, for now) so models can be independently verified.
A detailed view of all models that undergo the verification process can be found
in the <a href=\"https://alsetlab.github.io/NYPAModelTransformation/reports\">NYPA Model Transformation
reports</a>.
The entire result verification procedure is done using <a href=\"https://github.com/modelica-tools/csv-compare\">CSV-Compare</a>.</p>

<h4>Verification against PSAT</h4>
<p>A model of the library that implements a PSAT model is verified against PSAT 2.1.11 in the same way, with PSAT as
the reference. It is run in unit tests on a single-machine infinite-bus network, the network of
<a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIBPSAT\">Tests.BaseClasses.SMIBPSAT</a> or a variant of it, with the same data in
PSAT and in the Modelica tools: typically a fault and then a line opened and closed again in one run (a few tests have other disturbances), and, for most models,
steps of an input or a reference (field voltage, mechanical power, voltage or speed reference, or the load), each in
its own run. The model is verified when it starts at rest and every compared signal (bus voltages and angles, the rotor
speeds where the network has machines, and the outputs of the controllers and FACTS devices) stays within the tolerance of the PSAT reference, after
allowing 20 ms in time and except for at most 0.5 % of its samples, or two where that is more, a sample missing from a result counting as one outside, in Dymola, OpenModelica and System Modeler.
Models verified against PSAT have a teal dashed line
around them (<a href=\"modelica://OpenIPSL.Icons.VerifiedModelPSAT\">Icons.VerifiedModelPSAT</a>); the colour says
which tool a model was compared with. Each such model has a test in <code>OpenIPSL.Tests</code>, and its
documentation names the tests and what was not compared or not reached, such as a part that is not modelled.</p>

<p>Automatic regression testing is not yet configured in our Travis CI routine.</p>

</html>"));
end Testing;
