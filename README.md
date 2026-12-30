# Our Juniverse, in the browser

[Our Juniverse](https://github.com/kotselidis/our-juniverse) shows the solar system tonight with 1.6 million asteroids, the sky above your town, a flight among the stars, everything since the Big Bang, and Moon and Mars landings with the original radio. This version runs in the browser alone: the TornadoVM kernels run on your graphics card through WebGPU, and the rest of the Java runs as JavaScript.

**Open it: https://kotselidis.net/our-juniverse-web/**

You need a browser with WebGPU, such as a current Chrome, and a computer with about 3 GB of free memory. Most phones do not have enough.

## What is different

- You cannot ask the narrator questions, and you cannot steer with your hands. The original does both with neural networks on your own computer.
- The narrator was recorded with the voice of the original. Only what she says about the sky above a town is new each time, so there she speaks with a voice of your computer.
- The orbits of the asteroids are rounded a little, so that they load faster. Today that moves a typical one by about 500 km.
- The page does not say how busy the GPU and the CPU are, because a browser does not tell.
- The clouds of the Earth come from NASA when you open the page. If NASA does not answer, the Earth has none.

## Build it

With JDK 25:

```bash
./mvnw package
```

The first time, this also fetches the maps, photos and radio recordings. The site is then in `target/site`. Serve it from localhost or with `https`. TornadoVM is needed only if a kernel changes. The project was converted with [demo-to-go](https://github.com/kotselidis/demo-to-go).

## Data, photos and other sources

They are the same as in the original. **Credits** in the page lists them, and so does the [README of the original](https://github.com/kotselidis/our-juniverse).
