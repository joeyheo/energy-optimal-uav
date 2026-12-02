# MathWorks Global Student Challenge 2026, Project #237, and MathWorks reference quadrotor models

All pages accessed 2026-12-01 (via WebFetch summaries, `gh api`, raw GitHub). WebFetch returns model-summarised text, so exact wording of terms should be re-checked on the live page before submission.

## Deadline, time zone, eligibility, team rules, registration

### Takeaway
Official pages give the submission deadline as March 5, 2027 with NO time zone and NO time of day. The "1 p.m. EST" in the student's summary is not on the Global Student Challenge pages; it matches the format of a different MathWorks contest (Simulink Student Challenge 2025). Individuals may enter; undergrads qualify.

### Cited Findings
- Submission deadline: "Submissions must be received by March 5, 2027"; no time zone stated. Winners announced April 20, 2027. Judging period end date not stated. — [Challenge page](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge.html); [Submission form page](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge/submission-form.html)
- Registration page states no deadline and no time zone; a third-party listing also gives March 5, 2027 with no time zone. — [Registration form](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge/registration-form.html); [Internshala listing (third party)](https://internshala.com/competitions/?p=12601)
- Pattern only: Simulink Student Challenge 2025 used "January 09, 2026 (1 p.m. EST)". Not evidence for this contest. — [search result for Simulink Student Challenge submission page](https://au.mathworks.com/academia/students/competitions/student-challenge/simulink-student-challenge/submission-form.html)
- Eligibility: currently enrolled undergraduate or graduate students at degree-granting institutions; MathWorks employees excluded; free; entrant must be 18 or older. — [Challenge page](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge.html)
- Individuals or teams allowed; one team representative receives the prize; one prize per team. Submission form has team size dropdown 1, 2, 3, 4+. — same + [Submission form](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge/submission-form.html)
- Project must be from the listed categories (Autonomous Vehicles, Robotics, Drones, Sustainability and Renewable Energy, Wireless Communications); unlisted relevant projects may be cleared with MathWorks. — Challenge page
- Registration form fields: email, first/last name, country, university, category, project title, reCAPTCHA. Both forms displayed "Form submission is currently unavailable" on 2026-12-01. Page does not say whether registration is a prerequisite for submitting, and the submission form has no registration-ID field. — Registration form; Submission form
- Contact: capstones@mathworks.com (subject "Global Student Challenge 2026"). — Challenge page

### Inferences
- Because no time zone is published, treat the safe internal target as well before March 5, 2027 (e.g. submit by March 3) and email capstones@mathworks.com to ask for time and zone.
- Since the forms are currently closed, the student cannot confirm registration status via the form; ask MathWorks whether the earlier registration is recorded.

### Gaps
- No FAQ page or separate rules PDF was found; terms are embedded in the challenge page. Exact time-of-day and time zone unverified.
- Whether registration is mandatory for eligibility: not stated.

## Deliverables and judging

### Takeaway
Three deliverables: public GitHub repo with README/index.md, a YouTube video with #GlobalStudentChallenge2026, and the submission form. Rubric matches the student's summary exactly (100 points).

### Cited Findings
- Repo: code and docs in English; README or index.md covering title, problem statement, solution approach, how MATLAB, Simulink and generative AI were used, repo structure, key results. — [Challenge page](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge.html)
- Video: original; short problem intro, Simulink demo, generative AI showcase; 3 to 5 min recommended; "longer than 6 minutes will not be judged"; English or local language with captions; YouTube (BiliBili for China only). Terms say tag #GlobalStudentChallenge2026 goes in the video title; the marketing text says only "Include the tag". — Challenge page; [Submission form page](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge/submission-form.html)
- Submission form fields: competition name, team name, captain name/email, team size, university, country, category, project title, GitHub link, YouTube link, generative AI model type dropdown (includes "no AI tools"), terms checkbox, CAPTCHA. — Submission form
- Rubric: Depth of solution 20; Generative AI usage 20; Real-world applicability 15; Novelty 15; Code/models/documentation quality 15; Video creativity and originality 15. Tiebreak: depth, then applicability, then novelty. — Challenge page; Submission form page
- Judges: page says MathWorks engineers and subject matter experts; terms say MathWorks application support engineers. Decisions final. — Challenge page
- No written report is listed as a deliverable (the README serves that role). — Challenge page
- No explicit license requirement for the student's repo is stated. Public repo is required; entrant warrants originality and compliance with GitHub and third-party terms. — Challenge page

### Inferences
- A LICENSE file is not required, but one is advisable because MathWorks gets a broad promotional license regardless (see publication section).

### Gaps
- Whether private-then-public repo timing matters; whether video must be public vs unlisted (form field says "YouTube project link"; judges need access, so use public or unlisted but accessible).

## Modification rules during judging

### Takeaway
After entry, the submission cannot be modified in any way until judging ends; end date unspecified.

### Cited Findings
- "Once you enter a submission, the submission cannot be modified in any way until after the judging period is complete." — [Challenge page](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge.html); [Submission form page](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge/submission-form.html)
- MathWorks is not responsible for lost, late, or incomplete entries. — Submission form page

### Inferences
- Submit only when final; freeze the repo (tag a release, avoid pushing to the default branch) and do not edit the video or its title. Whether repo commits count as "modification" is not clarified; treat as yes.

### Gaps
- Judging period length unknown (winners announced April 20, 2027).

## Generative AI guidelines

### Takeaway
GenAI is encouraged but must be disclosed, tested, understood, and logged. It is worth 20 points and must be documented in the README.

### Cited Findings
- Challenge page: any AI tool allowed (examples include Claude Code, GitHub Copilot, MATLAB Copilot, Simulink Copilot, MATLAB Agentic Toolkit, MATLAB MCP Server); document use in README/index.md; scored on how "meaningfully" it supported workflow or solution. The page gives no further definition of "meaningful". — [Challenge page](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge.html)
- Wiki guidelines (applies to Challenge Project Hub work): use AI as supplement; review, understand, test every line; verify against official docs and correct toolboxes; be able to explain code and "expect evaluation of understanding" (may be asked to defend or modify); acknowledge non-trivial AI contributions by tool and role (e.g. in code comments, report); keep prompts or chat logs; do not fabricate data or citations; do not input confidential info into public tools. — [GenAI Guidelines wiki](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/wiki/Generative-AI-Guidelines) (read via raw wiki file)
- Consequences: untested, not understood, or "clearly AI-generated without integration" code is rejected; loss of rewards possible. — same wiki

### Inferences
- Document: tools, role per task, example prompts, what was verified/corrected, failures caught, log location. Keep a `docs/genai_log` with prompts.

### Gaps
- The wiki applies to the Project Hub in general; it is not explicitly cross-referenced from the Global Student Challenge page (the Hub README text I read did not mention the Global Student Challenge).

## Project #237 brief

### Takeaway
Project README recommends the Simscape Multibody "Quadcopter Drone Model in Simscape" (File Exchange 63580) or UAV Toolbox, plus Optimization Toolbox; difficulty is Master's/Doctoral.

### Cited Findings
- Title: "Energy-Optimal Trajectory Planning for Multirotor Drones"; project number 237; goal: optimization-based trajectory planning between initial and final points minimizing energy using quadrotor and battery dynamics. — [Project README](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Energy-Optimal%20Trajectory%20Planning%20for%20Multirotor%20Drones)
- Suggested steps: (1) build MATLAB/Simulink multirotor model with airframe, motor, battery, controller, leveraging UAV Toolbox or the Simscape Multibody quadcopter model; (2) energy objective from battery-motor parameter relation, ref [1]; (3) constraints: quadrotor, motor, battery dynamics, initial/final states, battery SoC; (4) solve with Optimization Toolbox for reference motor angular speeds (Simulink model reference example mentioned). Advanced: arrival time in objective; battery state of health (SoH) as a constraint. — Project README
- Background: UAV Toolbox examples (planning and control), Quadcopter Drone Model in Simscape (File Exchange 63580), Four Bar Linkage Optimization in Simscape (File Exchange 62371), Simscape Battery. — Project README
- Reference [1]: Schacht-Rodriguez et al., 2018, "Path planning generation algorithm for a class of UAV multirotor based on state of health of lithium polymer battery," J. Intell. Robot. Syst. 91(1), 115-131. — Project README
- Impact: increase mission time; difficulty "Master's, Doctoral"; expertise: drones, robotics, optimization, UAV. Discussion forum: github.com/mathworks/MathWorks-Excellence-in-Innovation/discussions/73. — Project README
- Project README contains no baselines, no expected-outcome list beyond the steps, and no explicit toolbox list beyond Optimization Toolbox, UAV Toolbox, Simscape Multibody, Simscape Battery. — Project README

### Inferences
- Required for the recommended path: MATLAB, Simulink, Optimization Toolbox, Simscape, Simscape Multibody (plus Simscape Electrical for the example's motor/battery); Simscape Battery optional.

### Gaps
- Exact required products of the File Exchange model not listed on its page; verify by opening the project (`Quadcopter_Drone.prj`) or `ver`.

## Discrepancy: which forms the project page links

### Takeaway
The project README links to "MathWorks Excellence in Innovation" signup/submission forms, which are the general Project Hub program, not the Global Student Challenge 2026 forms.

### Cited Findings
- Project README register/submit links point to `.../academia/student-challenge/mathworks-excellence-in-innovation-signup.html?...tfa_2=237` and `...-submission-form.html?...tfa_2=237`. — [Project README](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Energy-Optimal%20Trajectory%20Planning%20for%20Multirotor%20Drones)
- The Global Student Challenge forms are at `.../academia/students/competitions/student-challenge/global-student-challenge/registration-form.html` and `.../submission-form.html`, with the rubric and prizes above. — [Challenge page](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge.html)
- Hub repo also moved/mirrors as `mathworks/MathWorks-Excellence-in-Innovation` (links in the README point there). — GitHub API / README

### Inferences
- The Global Student Challenge submission must go through the Global Student Challenge submission form; the general Hub form likely does not enter the contest. Not confirmed by MathWorks; ask capstones@mathworks.com.

### Gaps
- Relationship between the two programs not documented on either page.

## MathWorks reference models and examples

### Takeaway
Best fit: Quadcopter Drone Model in Simscape (battery, motor, thermal, path following). Alternatives: Aerospace Blockset asbQuadcopter, UAV Toolbox Guidance Model and multirotor trajectory examples. No official MathWorks Crazyflie support package found.

### Cited Findings
- "Quadcopter Drone Model in Simscape" by Steve Miller, v26.1.1, updated 18 May 2026; description: multibody, electrical and thermal models follow a path to deliver a package. Project file `Quadcopter_Drone.prj`. Models include `quadcopter_package_delivery.slx` and `quadcopter_path_test_interp.slx`; README lists electric motors and battery for current draw and range, CAD chassis/props, cascaded PID, path following, Python weather queries, wind gusts, profitability app. — [File Exchange](https://www.mathworks.com/matlabcentral/fileexchange/63580-quadcopter-drone-model-in-simscape); [GitHub](https://github.com/mathworks/Quadcopter-Drone-Model-Simscape)
- License of that repo: LICENSE.md is BSD-style (retain copyright, binary redistribution notice, disclaimer) with clause 3: software and all modifications and derivatives are licensed "solely for use in conjunction with MathWorks products and service offerings." GitHub API reports NOASSERTION. — [LICENSE.md](https://github.com/mathworks/Quadcopter-Drone-Model-Simscape/blob/main/LICENSE.md)
- "Model a Quadcopter Based on Parrot Minidrones" (`openProject('asbQuadcopter')`): required products listed as Aerospace Blockset, Computer Vision Toolbox, Simulink 3D Animation, Signal Processing Toolbox, Optimization Toolbox, Simulink Control Design; Parrot support package for hardware. Page showed release R2026b. An older page lists Aerospace Toolbox, Control System Toolbox, Simulink Coder instead. — [Doc page](https://www.mathworks.com/help/aeroblks/quadcopter-project.html); [R2021a version](https://www.mathworks.com/help//releases/R2021a/aeroblks/quadcopter-project.html)
- "Plan Minimum Snap Trajectory for Quadrotor": UAV Toolbox and Navigation Toolbox; RRT* then `minsnappolytraj`. — [Doc page](https://www.mathworks.com/help/uav/ug/plan-minimum-snap-trajectory-for-quadrotor.html)
- `multirotorFlightTrajectory` object: piecewise 9th-degree polynomial trajectory from waypoints or mission. — [Doc page](https://www.mathworks.com/help/uav/ref/multirotorflighttrajectory.html)
- UAV Toolbox "Guidance Model" block: reduced-order multirotor/fixed-wing model with PD loops; inputs Roll, Pitch, YawRate, Thrust; low fidelity, fast; no battery model mentioned. — [Doc page](https://www.mathworks.com/help/uav/ref/guidancemodel.html)
- Simulink Control Design example "Quadrotor Control Using Model Reference Adaptive Control" opens `quadcopter_package_delivery` (Simulink and Simscape 6-DOF). — [Doc page](https://www.mathworks.com/help/slcontrol/ug/quadrotor-control-using-model-reference-adaptive-control.html)
- UAV Toolbox Support Package for PX4 Autopilots: SITL/HITL, code generation to Pixhawk-class boards; Windows and Ubuntu. — [Doc](https://www.mathworks.com/help/uav/px4-spkg.html); [File Exchange](https://www.mathworks.com/matlabcentral/fileexchange/70016-uav-toolbox-support-package-for-px4-autopilots)
- Support package for Parrot Minidrones exists; no official MathWorks Crazyflie support package was found; Bitcraze says it has no MATLAB/Simulink access and points to community efforts. — [Parrot package](https://www.mathworks.com/matlabcentral/fileexchange/63318-simulink-support-package-for-parrot-minidrones); [Bitcraze forum](https://forum.bitcraze.io/viewtopic.php?p=15194)
- ArduPilot support examples exist (e.g. Design Position and Attitude Controllers for ArduCopter). — [Doc page](https://www.mathworks.com/help/uav/ardupilot/ref/position-attitude-control-example.html)

### Inferences
- Reuse of the Simscape model in a public repo appears permitted with the copyright and license notice retained; clause 3 restricts derivatives to use with MathWorks products, which is consistent with a MATLAB/Simulink challenge entry but should be stated in the README. Not legal advice.
- Original code should be clearly separated from MathWorks example code (e.g. `third_party/mathworks_quadcopter/` with its LICENSE.md).

### Gaps
- Required products of the Simscape quadcopter model (Simscape Electrical, Multibody, etc.) not confirmed; no UAV Toolbox "package delivery" example was found (a search for one returned none). R2026b release labels come from fetched summaries and may reflect page defaults; verify against the user's installed release.
- No Crazyflie hardware support package verified.

## Prizes and publication/IP terms

### Takeaway
Prizes $2,000/$1,500 global plus $500 regional; entrants keep IP but grant MathWorks a perpetual promotional license. Nothing found restricting academic publication.

### Cited Findings
- Prizes: 1st $2,000, 2nd $1,500, regional winners (APAC, AMER, EMEA) $500 each; global winners not eligible for regional awards; certificate and LinkedIn recommendation for eligible entries. — [Challenge page](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge.html)
- IP: entrants retain applicable IP; grant MathWorks perpetual, worldwide, royalty-free license to post descriptions and to use, modify, distribute, sublicense the submission for MathWorks promotional purposes; waive inspection/approval; winners authorize publicity; entrant warrants originality and non-infringement; Massachusetts law; MathWorks may modify or end the challenge. — Challenge page

### Inferences
- Because the repo and video are public, any later paper's novelty could be affected by prior public disclosure (prior-art, not a MathWorks rule); consider timing, and check venue and Olin policies. Uncertain.

### Gaps
- No clause on exclusivity or restricting later publication was found; the fetched text was a summary, so read the terms in full on the live page.
