import { withAuth } from "utils/auth";
import { getDockerStatuses } from "utils/docker/status";
import createLogger from "utils/logger";

const logger = createLogger("dockerStatuses");

async function handler(req, res) {
  try {
    const result = await getDockerStatuses(req.query.server);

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
