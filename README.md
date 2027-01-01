# Sphero Swarm

**Drives several Sphero Bolt robots to a goal past obstacles, using one overhead camera.**

Status: finished. This was a course project at Tufts University in autumn 2024. The code dates from November and December 2024, and the two papers date from December 2024.

[![Checks](https://github.com/phbui/sphero-swarm/actions/workflows/checks.yml/badge.svg)](https://github.com/phbui/sphero-swarm/actions/workflows/checks.yml)

![The display window of the brain server: an overhead view of the paper arena with orange obstacle tape, a purple goal, the roadmap in green and black, and a coloured circle for the estimated position of each robot](docs/images/navigation-display.png)

*The display window of the brain server, Figure 4 of the navigation paper (page 13).*

## Why

A swarm robot needs to know where it is, plan a path and correct its own motion. This project does all three with consumer robots and one camera, without extra sensors on the robots.

## How it works

1. The camera looks down on a paper arena. Orange tape marks obstacles and purple marks the goal. Each robot shows its own colour.
2. Colour masks in hue, saturation and value (HSV) find the obstacles, the goal and the robots.
3. A probabilistic roadmap (PRM) places up to 100 nodes in the free space and connects neighbours whose line crosses no obstacle.
4. Monte Carlo localization (MCL) tracks each robot with 500 particles and a Gaussian mixture model.
5. An A* search finds a path over the roadmap to the goal.
6. Each move is a heading and a duration. The first move shows the offset between the robot's compass and the camera's axes. Later moves update the speed from the distance that the robot covered.

Three servers share the work. The brain server sees and plans. The controller server holds one Bluetooth Low Energy (BLE) connection for each robot, each in its own process. The WebSocket server passes messages between them on port 8080.

![Data flow between the brain server, the WebSocket server, the controller server and the robots](docs/images/server-architecture.png)

*The data flow between the servers, Figure 1 of the navigation paper (page 3).*

## Results

**Navigation.** The system was tried first with one robot and then with three ([navigation paper](docs/sphero-swarm-navigation.pdf), page 13). Two videos show the trials: [one robot](https://youtu.be/COBFwmSk2Rg) and [three robots](https://youtu.be/y_hWa-OE-xM).

**Manual against autonomous control.** A follow-on study asked 11 participants to guide the robots by hand with a stick and then to watch them navigate on their own (course report by Phi Bui, Ju-Hung Chen, Joey Grossman and Saurya Koka, December 2024, pages 7 and 13).

| Question | Result | Page |
|---|---|---|
| Which mode was easier and gave more control? | 64% chose manual (7 of 11), 18% autonomous (2), 18% neither (2) | 16 |
| How many collisions in the trial with the most? | 7 autonomous, 6 manual (trial 2) | 15 |
| Did the number of collisions differ between the modes? | Manual had slightly fewer overall. The difference was not significant, t(6) = -1.146, p = 0.296 | 15, 16 |

The test counted missing values as zero collisions (page 16).

## Requirements

- Windows. The camera code uses DirectShow and the launch scripts are batch files.
- Python 3.10 to 3.13. The pinned packages install on Python 3.12.
- Node.js 18 or newer.
- One or more [Sphero Bolt](https://sphero.com/) robots, and a computer with Bluetooth. The project used five robots.
- An overhead camera that Windows sees as camera 0. The project used an Akaso Brave 4.
- A large sheet of paper as the arena, orange tape for the border and the obstacles, and purple tape for the goal.

The project ran on an Asus Zenbook 13 UX325EA laptop (navigation paper, page 2).

## Install

```bat
git clone https://github.com/phbui/sphero-swarm.git
cd sphero-swarm
requirements.bat
```

`requirements.bat` opens three windows. Two create a virtual environment and install the Python packages. The third installs the Node package. The same steps by hand are:

```bat
cd brain-server
python -m venv venv
venv\Scripts\pip install -r requirements.txt
cd ..\controller-server
python -m venv venv
venv\Scripts\pip install -r requirements.txt
cd ..\web-socket-server
npm ci
```

## Set up the robots and the camera

1. List your robots in `controller-server/spheros.py`. The `id` is the Bluetooth name of the robot, such as `SB-2E86`. Give each robot its own `color` from the keys of `brain-server/color_ranges.py`.
2. Fix the camera above the arena, and turn on the robots.
3. Run `mask.bat`. It opens the colour mask tool and connects to the robots so that they light up. Move the sliders until each mask shows only its own object.
4. Copy the slider values into `brain-server/color_ranges.py`. Press `q` in the mask window to close it.

## Run

```bat
run.bat
```

The script starts the three servers in separate windows. To start them by hand, use one window each, in this order:

```bat
cd web-socket-server && node server.js
cd brain-server && venv\Scripts\python receiver.py
cd controller-server && venv\Scripts\python receiver.py
```

The brain server draws the map when the controller server registers its robots. The robots move once all of them are connected.

### Without robots

- The WebSocket server runs alone on any system with Node.js: `cd web-socket-server && npm ci && node server.js`. It waits for clients on `ws://localhost:8080`.
- The colour mask tool needs only a camera: `brain-server\venv\Scripts\python mask_finder.py`.
- Navigation itself needs the camera and the robots. There is no simulation.

## Limits

- The launch scripts and the camera code are for Windows only.
- One camera limits the size of the arena (navigation paper, page 15).
- The speed of the laptop limited the number of robots and how often a new plan could be made (navigation paper, page 15).
- The colour ranges depend on the light in the room, so they need the set-up step above.

## Repository layout

| Path | Content |
|---|---|
| `brain-server/` | Camera, map, localization, planning and display |
| `controller-server/` | Bluetooth connections, movement and the light matrix of the robots |
| `web-socket-server/` | Message hub between the two servers |
| `mask_finder.py`, `mask.bat` | Colour mask tool |
| `requirements.bat`, `run.bat` | Install and launch scripts |
| `docs/` | The two papers, the figures and the source of a data flow diagram |

## Papers

- [Computer Vision-Guided Sphero Swarm Navigation via Probabilistic Localization, Planning, and Feedback-Based Movement](docs/sphero-swarm-navigation.pdf), Phi Bui, December 2024, 15 pages. Unpublished course paper, also on [are.na](https://www.are.na/block/33345533).
- Robot System Investigations: Manual vs Autonomous Controls, Phi Bui, Ju-Hung Chen, Joey Grossman and Saurya Koka, December 2024, 20 pages. Unpublished course report. It is not included in this repository.

## Credits

- **Philip (Phi) Bui**: system design, equipment, code and the navigation paper. For the study, the background, the algorithm and the discussion.
- **Ju-Hung Chen**: author of the study. Study design, survey, data, charts and light matrix animation.
- **Joey Grossman**: author of the study. Robot movement and work on the controller server and the WebSocket server.
- **Saurya Koka**: author of the study. Set-up and take-down of the experiment.

The project was made for the Tufts University courses CS 141 Probabilistic Robotics and CS 133 Human-Robot Interaction in autumn 2024. The study took place in the Nolop Maker Space at Tufts.

The robots are driven through [spherov2](https://github.com/artificial-intelligence-class/spherov2.py). One method is adapted from it, see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). An artificial intelligence (AI) tool, Claude Code, helped to prepare the documentation of release 1.0.0.

## How to cite

Use the "Cite this repository" button on GitHub, or [CITATION.cff](CITATION.cff). For the navigation paper:

```bibtex
@unpublished{bui2024spheroswarm,
  author = {Bui, Philip},
  title  = {Computer Vision-Guided Sphero Swarm Navigation via Probabilistic Localization, Planning, and Feedback-Based Movement},
  year   = {2024},
  month  = dec,
  note   = {Course paper, Tufts University},
  url    = {https://github.com/phbui/sphero-swarm}
}
```

## Licence

- The code in `brain-server/`, `mask_finder.py` and the batch files is by Philip Bui and is under the [MIT licence](LICENSE).
- The navigation paper and the figures in `docs/images/` and `docs/data-flow.drawio` are by Philip Bui and are under [Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/) (CC BY 4.0).
- The code in `controller-server/` and `web-socket-server/` is shared course work by Philip Bui and Joey Grossman. It is included with credit and is not under the MIT licence.

## Help

Ask a question or report a problem on the [issues page](https://github.com/phbui/sphero-swarm/issues).
