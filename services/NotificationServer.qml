import Quickshell.Services.Notifications as Notifications

Notifications.NotificationServer {
    imageSupported: true
    keepOnReload: false

    onNotification: notification => {
        notification.tracked = true;
    }
}