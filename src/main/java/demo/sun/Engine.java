package demo.sun;

import jakarta.inject.Inject;
import jakarta.inject.Singleton;
import java.util.Map;
import uk.ac.manchester.tornado.api.TornadoExecutionPlan;
import uk.ac.manchester.tornado.api.common.TornadoDevice;

/** What is under the hood, for the page: which GPU, and how long each kernel takes. A browser does not say how busy the computer is. */
@Singleton
public class Engine {

    /** @param load of the whole GPU, also from other programs, in percent, or -1 if nobody tells @param memory of it in use, in bytes, or -1 */
    record Gpu(String name, String backend, int cores, int load, long memory) {
    }

    record Tech(Gpu gpu, double picture, Map<String, Double> steps, long copied, int orbits, Map<String, String> versions, String music) {
    }

    @Inject
    Space space;
    @Inject
    Music music;

    private final Map<String, String> versions = versions();
    private Gpu gpu;

    static Map<String, String> versions() {
        try {
            var all = new java.util.TreeMap<String, String>();
            for (String line : Worlds.lines("versions.properties")) {
                all.put(line.split("=")[0], line.split("=")[1].replace("-jdk22plus", ""));
            }
            return all;
        } catch (java.io.IOException e) {
            throw new java.io.UncheckedIOException(e);
        }
    }

    Tech now() throws Exception {
        if (gpu == null) {
            TornadoDevice device = space.borrow(TornadoExecutionPlan::getDefaultDevice);
            gpu = new Gpu(device.getPhysicalDevice().getDeviceName().strip(), device.getTornadoVMBackend().name(), 0, -1, -1);
        }
        var meter = space.meter();
        return new Tech(gpu, meter.picture(), meter.steps(), meter.copied(), space.solving(), versions, music.last());
    }
}
