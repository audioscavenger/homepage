import { withAuth } from "utils/auth";
import { getDockerStats } from "utils/docker/stats";
import createLogger from "utils/logger";

const logger = createLogger("dockerStats");

async function handler(req, res) {
  try {
    const result = await getDockerStats(req.query.server);

    if (result.error) {
      return res.status(500).send({ error: result.error });
    }

    return res.status(200).json(result);
  } catch (error) {
    if (error) {
      logger.error(error);
    }
    return res.status(500).send({
      error: { message: error?.message ?? "Unknown error" },
    });
  }
}

export default withAuth(handler);
