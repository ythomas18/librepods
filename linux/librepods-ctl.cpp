#include <QCoreApplication>
#include <QLocalSocket>
#include <QStringList>
#include <QTextStream>

static const char *USAGE =
    "Usage: librepods-ctl <command>\n"
    "\n"
    "Noise control:\n"
    "  noise:off           Disable noise control\n"
    "  noise:anc           Enable Active Noise Cancellation\n"
    "  noise:transparency  Enable Transparency mode\n"
    "  noise:adaptive      Enable Adaptive mode\n"
    "  noise:toggle        Switch between Noise Cancellation and Transparency\n"
    "  noise:next          Cycle through all modes\n"
    "\n"
    "Conversational awareness:\n"
    "  ca:on | ca:off | ca:toggle\n"
    "\n"
    "Window:\n"
    "  open                Show the main window\n"
    "  settings            Show the settings page\n"
    "\n"
    "Info:\n"
    "  status              Print connection, mode and battery levels\n"
    "                      e.g. \"connected mode=anc left=80 right=75+ case=40\" (+ = charging)\n";

int main(int argc, char *argv[]) {
    QCoreApplication app(argc, argv);
    QTextStream err(stderr);
    QTextStream out(stdout);

    static const QStringList commands = {
        "noise:off", "noise:anc", "noise:transparency", "noise:adaptive", "noise:toggle", "noise:next",
        "ca:on", "ca:off", "ca:toggle", "open", "settings", "status",
    };

    if (argc < 2) {
        err << USAGE;
        return 1;
    }

    const QString command = QString::fromLocal8Bit(argv[1]);
    if (command == "-h" || command == "--help") {
        out << USAGE;
        return 0;
    }
    if (!commands.contains(command)) {
        err << "Unknown command: " << command << "\n\n" << USAGE;
        return 1;
    }

    QLocalSocket socket;
    socket.connectToServer("app_server");

    if (!socket.waitForConnected(500)) {
        err << "Could not connect to librepods (is it running?)\n";
        return 1;
    }

    socket.write(command.toUtf8());
    socket.flush();
    socket.waitForBytesWritten(200);

    if (command == "status") {
        QByteArray reply;
        while (socket.waitForReadyRead(1000))
            reply += socket.readAll();
        reply += socket.readAll();
        if (reply.isEmpty()) {
            err << "No answer from librepods\n";
            return 1;
        }
        out << QString::fromUtf8(reply);
        return 0;
    }

    socket.disconnectFromServer();
    return 0;
}
