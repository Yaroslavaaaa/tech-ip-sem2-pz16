## Практическая работа №16. Вуйко Ярослава, ЭФМО-01-25
### Публикация приложения в Kubernetes (минимальный манифест). 29.05.2026

### Использованный Kubernetes стенд и настройка kubectl

В ходе выполнения практического задания использовался локальный Kubernetes, встроенный в Docker Desktop.

Настройка окружения:

- Docker Desktop установлен и запущен
- Включён встроенный Kubernetes
- Kubernetes автоматически сконфигурировал доступ для `kubectl`
- Проверка окружения выполнена командой:

<img width="547" height="76" alt="image" src="https://github.com/user-attachments/assets/fb835709-c4df-491b-8bd9-8039ffb2524f" />




### Способ доставки Docker-образа в кластер

Docker-образ приложения был собран локально:

<img width="1174" height="267" alt="image" src="https://github.com/user-attachments/assets/b55a618b-d8bb-496e-8b9d-e2a182b2b9dc" />

После сборки образ стал доступен в локальном Docker daemon, который используется Kubernetes в Docker Desktop.



### Манифесты Kubernetes

#### 3.1 ConfigMap

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: tasks-config

data:
  TASKS_PORT: "8082"
  LOG_LEVEL: "info"
```

Назначение:

* TASKS_PORT — порт приложения
* LOG_LEVEL — уровень логирования


#### Deployment



```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tasks
spec:
  replicas: 1
  selector:
    matchLabels:
      app: tasks
  template:
    metadata:
      labels:
        app: tasks
    spec:
      containers:
        - name: tasks
          image: techip-tasks:0.1
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8082

          envFrom:
            - configMapRef:
                name: tasks-config

          readinessProbe:
            httpGet:
              path: /health
              port: 8082
            initialDelaySeconds: 3
            periodSeconds: 5

          livenessProbe:
            httpGet:
              path: /health
              port: 8082
            initialDelaySeconds: 5
            periodSeconds: 10
```





#### Service


```yaml
apiVersion: v1
kind: Service
metadata:
  name: tasks

spec:
  selector:
    app: tasks

  ports:
    - port: 8082
      targetPort: 8082

  type: ClusterIP
```


### Команды применения и проверки

Применение манифестов:

```bash
kubectl apply -f deploy/k8s/configmap.yaml
kubectl apply -f deploy/k8s/deployment.yaml
kubectl apply -f deploy/k8s/service.yaml
```


### Демонстрация доступа к приложению


<img width="619" height="94" alt="image" src="https://github.com/user-attachments/assets/57f5e91a-1fc4-4aa9-af0a-36b09fdddd2f" />


#### Проверка health endpoint

<img width="486" height="86" alt="image" src="https://github.com/user-attachments/assets/bfcacd46-9815-4b5e-a0af-7f16d0bead25" />


### Масштабирование (replicas)


<img width="622" height="170" alt="image" src="https://github.com/user-attachments/assets/a24c63e7-dba7-4bc5-9362-2f9cee26ffce" />


## Контрольные вопросы



### 1. Чем Pod отличается от Deployment?
Pod — это минимальная единица запуска контейнера в Kubernetes.
Deployment управляет Pod’ами и обеспечивает:масштабирование, обновление, восстановление при падении

### 2. Зачем нужен Service и почему нельзя “ходить прямо в Pod”?
Pod имеет динамический IP, который может изменяться.
Service предоставляет:стабильный адрес, балансировку нагрузки, абстракцию над Pod’ами


### 3. Чем readiness probe отличается от liveness probe?
- readinessProbe — проверяет, готов ли Pod принимать трафик
- livenessProbe — проверяет, “жив” ли процесс, и перезапускает его при зависании


### 4. Зачем нужен ConfigMap и чем он отличается от Secret?
- ConfigMap — хранит обычные конфигурационные данные (порты, URL, логирование)
- Secret — хранит чувствительные данные (пароли, токены), в зашифрованном виде

### 5. Почему важно использовать теги образов, а не только latest?
Использование тегов позволяет фиксировать версию приложения, избегать неожиданных обновлений, обеспечивать воспроизводимость деплоя

igMap) для защиты**
* или подготовить **устный ответ для преподавателя (короткие формулировки)**
