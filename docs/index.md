---
title: Run your coding agent like an engineering team
description: "RDF gives Claude Code a planner, an engineer, QA and a reviewer who work by your project's rules, from first idea to release. Core commands for Codex and Antigravity CLI."
layout: landing
nav_exclude: true
permalink: /
---
<div class="hero"><div class="wrap">
<div class="split">
<div>
<p class="stamp">Open source, for coding agents</p>
<h1>Run your coding agent <span>like an engineering team.</span></h1>
<p class="lead">RDF gives it a planner, an engineer, QA and a reviewer who pushes back, on the design as well as the code. They work by your project's rules, from first idea to release.</p>
</div>
<div class="panel">
<header><h3>One real change, start to finish</h3>
<p>RDF promised that an agent couldn't commit outside its task. In other people's projects, that check never ran.</p></header>
<ol>
<li><b>spec</b><span>The reviewer's simpler design <em>replaced the first one</em></span></li>
<li><b>plan</b><span>3 phases. Review found <em>2 must-fixes</em>, both resolved</span></li>
<li><b>build</b><span>3 commits. Tests went from 423 to 443</span></li>
<li><b>review</b><span>File names with quotes were <em>wrongly refused</em>. Fixed</span></li>
<li><b>ship</b><span>Version 3.8.1, with CI green</span></li>
</ol>
<a href="{{ '/real-change.html' | relative_url }}">Follow it through the spec, plan and commits &rarr;</a>
</div>
</div>
<div class="install">
<div class="cmd"><b aria-hidden="true">$</b><code id="install">claude plugin marketplace add rfxn/rdf &amp;&amp; claude plugin install rdf@rdf</code><button type="button" data-copy="install">Copy</button></div>
<p>Then run <code>/rdf:r-init</code> in your project. For Codex, Antigravity CLI or the <code>rdf</code> command, <a href="{{ '/quickstart.html' | relative_url }}">install from source</a>.</p>
</div>
</div></div>

<section class="wrap" id="team">
<h2>Meet the team</h2>
<p class="sub">In Claude Code, each job has its own agent. QA, the reviewer and the user tester have no edit tools: they report, and the engineer fixes.</p>
<div class="grid">
<div class="card"><p class="when">design it</p><h3>Planner</h3><p>Researches the options, then writes the design and the plan.</p></div>
<div class="card push"><p class="when">design it</p><h3>Reviewer, on the design</h3><p>Argues with the spec and the plan before you approve either.</p></div>
<div class="card"><p class="when">build it</p><h3>Dispatcher</h3><p>Runs the plan phase by phase and picks the checks each one needs.</p></div>
<div class="card"><p class="when">build it</p><h3>Engineer</h3><p>Writes a failing test, then the code that passes it.</p></div>
<div class="card push"><p class="when">check it</p><h3>QA</h3><p>Runs your project's own lint, tests and rules.</p></div>
<div class="card push"><p class="when">check it</p><h3>Reviewer, on the code</h3><p>Tries to break the change and shows how it did.</p></div>
<div class="card push"><p class="when">check it</p><h3>User tester</h3><p>Installs it and uses it the way your customer would.</p></div>
<div class="card push"><p class="when">check it</p><h3>Claims checker</h3><p>Checks what you're about to post against the source.</p></div>
</div>
<p class="note"><a href="{{ '/agents.html' | relative_url }}">What each agent does, and how to call one yourself</a></p>
</section>

<section class="wrap" id="focus">
<h2>What the code is. What you're doing. What you touch.</h2>
<p class="sub">Three things shape how the team works. You set one of them; RDF works out the other two.</p>
<div class="grid three">
<div class="card"><p class="when">once per project</p><h3>Your stack</h3><p>A profile holds the rules for your language and tools. <code>rdf init</code> detects it: 13 profiles, from Python to Terraform.</p></div>
<div class="card focus"><p class="when">once per session</p><h3>Your focus</h3><p>A mode says what you're doing right now. You pick it with <code>/r-mode</code>, and the whole team changes how it works.</p></div>
<div class="card push"><p class="when">every change</p><h3>Your risk</h3><p>RDF looks at what a change touches and picks the checks, from a quick self-report to a full review.</p></div>
</div>
<h3 style="margin-top:44px">Same team, different job</h3>
<div class="scroll"><table>
<thead><tr><th scope="col" style="width:20%">In this mode</th><th scope="col" style="width:38%">The planner starts by asking</th><th scope="col" style="width:42%">The work can't pass without</th></tr></thead>
<tbody>
<tr><th scope="row" class="mode"><code>development</code></th><td>What should this do, and what is best practice?</td><td>The checks that fit what you touched</td></tr>
<tr><th scope="row" class="mode"><code>security</code></th><td>How would someone attack this?</td><td>QA and a review on every phase. Security findings block</td></tr>
<tr><th scope="row" class="mode"><code>debugging</code></th><td>What are the likely causes, ranked by evidence?</td><td>A test that reproduces the bug, before the fix</td></tr>
<tr><th scope="row" class="mode"><code>refactoring</code></th><td>What calls this, and what does it call?</td><td>Proof that behavior didn't change and no old name is left</td></tr>
<tr><th scope="row" class="mode"><code>performance</code></th><td>What is slow, and how do we know?</td><td>Before and after numbers, with no path over 5% slower</td></tr>
<tr><th scope="row" class="mode"><code>migration</code></th><td>What breaks, and how do we roll back?</td><td>All four checks, with the rollback tested too</td></tr>
<tr><th scope="row" class="mode"><code>documentation</code></th><td>What is missing or out of date?</td><td>A source for every statement, and a user test</td></tr>
</tbody></table></div>
<p class="note"><a href="{{ '/profiles-modes.html' | relative_url }}">How profiles, modes and checks combine</a></p>
</section>

<section class="wrap" id="start">
<h2>Start from what you have</h2>
<div class="scroll"><table>
<thead><tr><th scope="col" style="width:24%">You have</th><th scope="col" style="width:28%">Run</th><th scope="col" style="width:48%">You get</th></tr></thead>
<tbody>
<tr><th scope="row">An idea</th><td class="run"><code>/r-spec</code></td><td>A design that a reviewer has tried to break</td></tr>
<tr><th scope="row">A spec</th><td class="run"><code>/r-plan</code></td><td>Small phases, each with its files and tests</td></tr>
<tr><th scope="row">A bug</th><td class="run"><code>/r-plan --bugfix</code></td><td>A failing test first, then the fix</td></tr>
<tr><th scope="row">A plan</th><td class="run"><code>/r-build</code></td><td>Tested commits, one phase at a time</td></tr>
<tr><th scope="row">A finished branch</th><td class="run"><code>/r-ship</code></td><td>Checks, a changelog and a pull request</td></tr>
<tr><th scope="row">Any diff</th><td class="run"><code>/r-review</code></td><td>A second opinion that tries to prove you wrong</td></tr>
</tbody></table></div>
<p class="note">Installed as a plugin? Add the prefix: <code>/rdf:r-spec</code>.</p>
</section>

<section class="wrap" id="checks">
<h2>Small change, light check. Risky change, full review.</h2>
<div class="scroll"><table>
<thead><tr><th scope="col" style="width:30%">The change touches</th><th scope="col" style="width:22%">Checks</th><th scope="col" style="width:48%">What the last one adds</th></tr></thead>
<tbody>
<tr><th scope="row">Docs or comments</th><td><ul class="dots" aria-label="Check 1"><li class="on">1</li><li>2</li><li>3</li><li>4</li></ul></td><td>The engineer shows what changed</td></tr>
<tr><th scope="row">One file</th><td><ul class="dots" aria-label="Checks 1 and 2"><li class="on">1</li><li class="on">2</li><li>3</li><li>4</li></ul></td><td>QA runs your project's lint and tests</td></tr>
<tr><th scope="row">Several files</th><td><ul class="dots" aria-label="Checks 1, 2 and part of 3"><li class="on">1</li><li class="on">2</li><li class="part">3</li><li>4</li></ul></td><td>A reviewer looks for sloppy code and regressions</td></tr>
<tr><th scope="row">Credentials, shared code</th><td><ul class="dots" aria-label="Checks 1, 2 and 3"><li class="on">1</li><li class="on">2</li><li class="on">3</li><li>4</li></ul></td><td>The review adds a security pass</td></tr>
<tr><th scope="row">The command line</th><td><ul class="dots" aria-label="All four checks"><li class="on">1</li><li class="on">2</li><li class="on">3</li><li class="on">4</li></ul></td><td>A user tester tries it like a customer</td></tr>
</tbody></table></div>
<p class="note">You never tag a change by hand. <a href="{{ '/pipeline.html' | relative_url }}">How the checks are chosen</a></p>
</section>

<section class="wrap" id="proof">
<h2>Challenged before it's built. Checked before it ships.</h2>
<div class="grid two">
<div class="card push"><p class="when">before any code was committed</p><h3>The first design was dropped</h3><p>The reviewer raised six must-fixes on a design for RDF's own commit guard. Its simpler alternative is what shipped.</p><p><a href="{{ '/real-change.html' | relative_url }}">Follow the change</a></p></div>
<div class="card push"><p class="when">before it was released</p><h3>Wrong in 11 of 25 tries</h3><p>The reviewer started two sessions at once and caught one running on the other's account. After the fix, 0 of 25.</p><p><a href="{{ '/example-review.html' | relative_url }}">Read the full review</a></p></div>
</div>
</section>

<section class="wrap" id="sessions">
<h2>Made for people who live in SSH</h2>
<p class="sub">Start with <code>rdf c -t</code>. Lose your connection, come back with <code>rdf attach</code>. See every live session, on every account, with <code>rdf peers</code>. These need the source install.</p>
<img class="figure" src="{{ '/assets/sessions.svg' | relative_url }}" width="830" height="232" alt="The network drops and your terminal ends, but the session keeps working until rdf attach brings you back">
<p class="note"><a href="{{ '/accounts.html' | relative_url }}">Sessions and accounts</a></p>
</section>

<section class="wrap" id="docs">
<h2>Find your way</h2>
<ul class="links">
<li><a href="{{ '/quickstart.html' | relative_url }}">Quickstart <span>Add RDF to a repo in five minutes</span></a></li>
<li><a href="{{ '/demo-walkthrough.html' | relative_url }}">Demo walkthrough <span>What each command prints, from spec to ship</span></a></li>
<li><a href="{{ '/commands.html' | relative_url }}">Slash commands <span>All 38, by what you want to do</span></a></li>
<li><a href="{{ '/cli.html' | relative_url }}">The rdf command <span>Install, check, launch and measure</span></a></li>
<li><a href="{{ '/multi-tool-parity.html' | relative_url }}">Codex and Antigravity CLI <span>What works in each tool</span></a></li>
<li><a href="{{ '/token-usage.html' | relative_url }}">Token usage <span>What your sessions cost, read from local files</span></a></li>
</ul>
<p class="count">7 agents · 38 commands · 13 profiles · 5 adapters · 7 modes</p>
</section>

<div class="close"><div class="wrap">
<h2>Built for tools that run on ~350,000 servers</h2>
<p class="sub">APF, LMD and BFD are security tools, so a bad change is expensive. RDF is how they are built. <a href="{{ '/production.html' | relative_url }}">The numbers</a></p>
<div class="install"><div class="cmd"><b aria-hidden="true">$</b><code id="install2">claude plugin marketplace add rfxn/rdf &amp;&amp; claude plugin install rdf@rdf</code><button type="button" data-copy="install2">Copy</button></div></div>
</div></div>

<script>
document.querySelectorAll('[data-copy]').forEach(function (b) {
  if (!navigator.clipboard) { b.hidden = true; return; }
  b.addEventListener('click', function () {
    navigator.clipboard.writeText(document.getElementById(b.dataset.copy).textContent).then(function () {
      b.textContent = 'Copied'; setTimeout(function () { b.textContent = 'Copy'; }, 1600);
    });
  });
});
</script>
