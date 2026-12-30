package demo.sun;

import io.quarkus.websockets.next.CloseReason;
import io.quarkus.websockets.next.OnClose;
import io.quarkus.websockets.next.OnOpen;
import io.quarkus.websockets.next.OnTextMessage;
import io.quarkus.websockets.next.WebSocket;
import io.quarkus.websockets.next.WebSocketConnection;
import io.vertx.core.buffer.Buffer;
import jakarta.inject.Inject;
import jakarta.inject.Singleton;
import org.jboss.logging.Logger;
import tools.jackson.databind.ObjectMapper;

/** The page asks for one picture after the other, and says where to go. The newest page gets the pictures. */
@Singleton
@WebSocket(path = "/space")
public class SpaceSocket {

    private static final int MOVED = 4000; // tells the older page not to come back by itself
    private static final Logger LOG = Logger.getLogger("Space");

    /** One of them: a look, which asks for a picture; the id of a world to fly to; how many days pass in a second; a Julian day; now; the next eclipse; or a moment in the life of the Sun, with the seconds for its chapter, and whether it goes on, or a moment of a mission. Below 0 it is tonight again. */
    public record Wish(Space.Look look, String go, Double pace, Double when, Boolean now, Boolean eclipse, Double life, Double lasts, Boolean play, String mission, Hands hands, Stand stand, String gaze, Boolean daylight, Among among) {
    }

    /** Somebody flies among the stars. @param leave true to begin at the Sun @param to a star or a constellation, "sun" or "out" @param years from now, in thousands @param play whether time runs */
    public record Among(boolean leave, String to, Double years, Boolean play) {
    }

    /** Somebody stands on the ground and looks up. @param look the id of a world to see first, or null */
    public record Stand(String town, String country, double jd, String look, boolean daylight) {
    }

    /** Somebody flies the lander of Apollo 11. @param take true to get it anew @param begin true to start the clock @param auto the computer flies @param fuel for how many seconds, or 0 for as much as in 1969 */
    public record Hands(boolean take, boolean begin, boolean auto, double ahead, double right, double up, double fuel) {
    }

    /** @param doing while it starts @param asteroids what they are doing, if they are not here yet @param took how long the picture took, in ms */
    public record News(boolean ready, String doing, Space.State state, int rocks, String asteroids, double took) {
    }

    @Inject
    Space space;
    @Inject
    ObjectMapper json;

    private volatile WebSocketConnection page;

    @OnOpen
    void open(WebSocketConnection next) {
        var before = page;
        page = next;
        if (before != null && before.isOpen()) {
            before.close(new CloseReason(MOVED, "moved")).subscribe().with(done -> { }, failed -> { });
        }
    }

    @OnClose
    void close(WebSocketConnection gone) {
        if (page == gone) {
            page = null;
        }
    }

    @OnTextMessage
    void wish(String text, WebSocketConnection from) throws Exception {
        var wish = json.readValue(text, Wish.class);
        if (!space.ready()) {
            send(from, new News(false, space.doing(), null, 0, null, 0));
        } else if (wish.look != null) {
            var frame = space.frame(wish.look);
            show(from, json.writeValueAsString(new News(true, null, frame.state(), space.count(), space.asteroids(), frame.took())), Buffer.buffer(frame.picture()));
        } else if (wish.hands != null) {
            if (wish.hands.take) {
                space.take(Math.clamp(wish.hands.fuel, 0, 600));
            } else {
                space.steer(new Pilot.Stick(Math.clamp(wish.hands.ahead, -1, 1), Math.clamp(wish.hands.right, -1, 1), Math.clamp(wish.hands.up, -1, 1)), wish.hands.begin, wish.hands.auto);
            }
        } else if (wish.stand != null) {
            space.stand(wish.stand.town, wish.stand.country, wish.stand.jd, wish.stand.look, wish.stand.daylight);
        } else if (wish.among != null) {
            if (wish.among.leave) {
                space.depart();
            }
            space.among(wish.among.to, wish.among.years, wish.among.play);
        } else if (wish.gaze != null) {
            space.gaze(wish.gaze);
        } else if (wish.daylight != null) {
            space.daylight(wish.daylight);
        } else if (wish.go != null) {
            space.go(wish.go);
        } else if (wish.pace != null) {
            space.pace(wish.pace);
        } else if (wish.when != null) {
            space.when(wish.when);
        } else if (wish.now != null) {
            space.today();
        } else if (wish.eclipse != null) {
            space.eclipse();
        } else if (wish.life != null && wish.life < 0) {
            space.tonight();
        } else if (wish.life != null && wish.mission != null) {
            space.travel(wish.mission, wish.life, wish.lasts == null ? 20 : wish.lasts, Boolean.TRUE.equals(wish.play));
        } else if (wish.life != null) {
            space.tell(wish.life, wish.lasts == null ? 20 : wish.lasts, Boolean.TRUE.equals(wish.play));
        }
    }

    private void send(WebSocketConnection to, Object news) {
        if (to.isOpen()) {
            try {
                to.sendTextAndAwait(json.writeValueAsString(news));
            } catch (RuntimeException e) { // the page left just now
                LOG.debug("Nobody is there", e);
            }
        }
    }

    /** Sends a picture and what belongs to it, and does not wait: the GPU can draw the next one meanwhile. The page never asks for more than two at a time. */
    private static void show(WebSocketConnection to, String news, Buffer picture) {
        if (to.isOpen()) {
            to.sendText(news).chain(() -> to.sendBinary(picture)).subscribe().with(done -> { }, e -> LOG.debug("Nobody is there", e)); // the page left just now
        }
    }
}
