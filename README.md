# Hearo AI

Hearo AI helps Deaf and hard-of-hearing users communicate and learn sign language. The **Android app** brings together BISINDO alphabet recognition, voice and text tools, learning activities, and an AI assistant. The **web platform** supports classroom learning with a SIBI and BISINDO dictionary, teacher-led quizzes, and progress reports for students and parents.

[Android setup](SETUP_GUIDE.md) · [Web setup](web/README.md) · [Figma Design](https://www.figma.com/design/NJjAoekc5g2P1dMD6Z9AEq/HEARO-PROJECT?node-id=367-6217) · [FigJam](https://www.figma.com/board/9yFDS9SbCjgKNGObVWWJEO/HEARO-FIGJAM?node-id=0-1) · [Security policy](SECURITY.md)

![Hearo AI dashboard design preview](UI/UX/assets/Dashboard.png)

## Android app

The mobile app is built with Flutter and Dart. It connects to three services: a Next.js API for accounts and learning data, a Flask service for sign recognition, and a FastAPI service for the AI assistant.

| Feature | What it does |
| --- | --- |
| Hearo Sign | Sends camera images to the Flask detection service. The repository includes YOLO model weights for recognizing the BISINDO alphabet. |
| Hearo Voice | Supports communication through speech and text. Users can save frequently used phrases for later conversations. |
| Hearo Learn | Organizes learning into levels, lessons, quizzes, and games. The mobile API records progress and scores. |
| AI Assistant | Provides a chat interface connected to a FastAPI service. Model provider credentials are configured on the server. |

## Web platform

The web platform uses React, Vite, and Tailwind CSS for the interface and Laravel, Sanctum, and MySQL for the API and data storage.

| User | What they can do |
| --- | --- |
| Student | Join a class using a teacher’s code, browse the SIBI and BISINDO dictionary, practice sentence structure with Hearo Refine, complete quizzes, and review learning progress. |
| Teacher | Create classes, share learning materials, assign quizzes, review results, and approve requests from parents to link a student account. |
| Parent | Follow a linked student’s learning history, quiz results, and progress after the teacher approves the account link. |

## Repository guide

| Directory | Contents |
| --- | --- |
| [mobile/frontend](mobile/frontend/) | Flutter Android client. Its [API configuration](mobile/frontend/lib/services/api_service.dart) defines the addresses for the mobile API, sign detection service, and chatbot. |
| [mobile/backend](mobile/backend/) | Next.js API for mobile accounts, profiles, learning progress, and other app data. Uses Prisma, MySQL, and JWT authentication. |
| [mobile/Artifical Intellegence/bisindo-service](mobile/Artifical%20Intellegence/bisindo-service/) | Flask service for image inference, including YOLO model weights for BISINDO alphabet recognition. |
| [mobile/Artifical Intellegence/MyChatBot](mobile/Artifical%20Intellegence/MyChatBot/) | FastAPI chatbot service and model provider integration. |
| [web/frontend](web/frontend/) | React, Vite, and Tailwind CSS interface for students, teachers, and parents. |
| [web/backend](web/backend/) | Laravel API for the web platform, including Sanctum authentication and MySQL storage. |
| [mobile/Artifical Intellegence/python](mobile/Artifical%20Intellegence/python/) | Scripts for collecting sign samples, preparing datasets, training a classifier, and running inference. |
| [UI/UX](UI/UX/) | Design documentation, dashboard preview, and prototype reference. |

## Run locally

Clone the repository first.

```sh
git clone https://github.com/nfalarief/Hearo-APP.git
cd Hearo-APP
```

### Android

Follow the [Android setup guide](SETUP_GUIDE.md) to prepare MySQL, install dependencies, and start the services below.

| Service | Directory | Default local address |
| --- | --- | --- |
| Mobile API | `mobile/backend/` | `http://localhost:3000/api/v1` |
| BISINDO detection | `mobile/Artifical Intellegence/bisindo-service/` | `http://localhost:5000` |
| AI chatbot | `mobile/Artifical Intellegence/MyChatBot/` | `http://localhost:8000` |

Configure the chatbot provider credentials in `mobile/Artifical Intellegence/MyChatBot/.env`. For a USB-connected Android device with debugging enabled, forward the three service ports before launching Flutter.

```sh
adb reverse tcp:3000 tcp:3000
adb reverse tcp:5000 tcp:5000
adb reverse tcp:8000 tcp:8000

cd mobile/frontend
flutter pub get
flutter run
```

Use a disposable local database for the demo seed. Generate your own JWT secrets and keep AI provider keys on the server.

### Web

Follow the [web setup guide](web/README.md) to configure the Laravel database, run migrations, and start the Vite frontend. The frontend reads the Laravel API address from `VITE_API_BASE_URL`.

### Running Android and web together

The mobile chatbot and Laravel both use port `8000` by default. To run them on the same machine, leave the chatbot on `8000` and start Laravel on `8001`. From the repository root, run:

```sh
cd web/backend
php artisan serve --port=8001
```

Set the following value in the web frontend’s local environment, then restart Vite.

```env
VITE_API_BASE_URL=http://127.0.0.1:8001/api
```

## Design and research

The team used Design Thinking to study communication barriers, prototype accessible interactions, and evaluate usability. The associated research is titled *A Design Thinking Approach to Developing an AI-Driven Mobile Experience for Deaf Inclusivity*.

| Resource | Link |
| --- | --- |
| Interface design | [Open HEARO PROJECT in Figma Design](https://www.figma.com/design/NJjAoekc5g2P1dMD6Z9AEq/HEARO-PROJECT?node-id=367-6217) |
| Collaborative project board | [Open HEARO FIGJAM](https://www.figma.com/board/9yFDS9SbCjgKNGObVWWJEO/HEARO-FIGJAM?node-id=0-1) |

## Development team

### Mobile development — Class of 2024

| Name | Student ID | Role | Main focus |
| --- | --- | --- | --- |
| Naufal Arief Rahman | 24783091 | UI/UX Designer | Mobile interfaces, user flows, wireframes, Figma prototypes, and accessibility. |
| Dede Aprizal | 24783075 | Documentation & Research | Research references, technical documentation, and project records. |
| Muhammad Kelvin Azzufar | 24783088 | AI Developer | Computer vision, sign recognition models, and inference integration. |
| Muhammad Adji Saputra | 24783120 | Frontend Developer | Flutter screens, navigation, and interactive components. |
| Saddam Rexa Yaumi Arfah | 24783098 | Backend Developer | Mobile backend services, API integration, and data processing. |

### Web development — Class of 2025

| Name | Student ID | Role | Main focus |
| --- | --- | --- | --- |
| Yudhas Agali Arya Cogati | 25783068 | Backend Developer | Web APIs, server logic, and database integration. |
| Chayara Alima | 25783109 | Data Developer | Dataset preparation, organization, and processing for web features. |
| Diva Vi Baiti NurJanah | 25783113 | UX Researcher | User research, needs analysis, and web usability evaluation. |
| Evo Ramadha Thoriq | 25783114 | Frontend Developer | Responsive layouts, interface implementation, and frontend functionality. |
| Fauz Mulya Vaifriel | 25783116 | UI Designer | Visual design, reusable components, and interface consistency. |
| Javier Farid Fatin | 25783120 | UX Designer | User flows, wireframes, and interaction design. |


### Analysis and design — Class of 2026

| Name | Student ID | Role | Main focus |
| --- | --- | --- | --- |
| Ameli Hista Silya | 26783040 | Analysis & Design | Product requirements and user needs. |
| Bunga Hairun Nisa | 26783044 | Analysis & Design | Feature analysis and design planning. |
| Davi Alfarizki | 26783045 | Analysis & Design | System analysis and product requirements. |
| Lefi Lista Taryana | 26783054 | Analysis & Design | Interface and user experience analysis. |
| Reta Emanda Putri | 26783065 | Analysis & Design | Product research and design documentation. |

## Security

To report a vulnerability involving a Hearo AI component or user data, follow the private reporting instructions in [SECURITY.md](SECURITY.md).

## License

This project is developed for educational, research, and portfolio purposes.

All rights reserved by the Hearo AI development team.
