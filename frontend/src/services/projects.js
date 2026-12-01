/**
 * Project fields used by the public gallery.
 * @typedef {Object} Project
 * @property {string} id
 * @property {number} prNumber
 * @property {string} title
 * @property {string} team
 * @property {string} author
 * @property {string} description
 * @property {string} completed
 * @property {'live'|'pending'} status
 * @property {string|null} demoUrl
 * @property {string} submissionUrl
 */

/**
 * Both the current JSON file and a future API return { updatedAt, projects }.
 * Configure VITE_PROJECTS_API_URL at build time when the API is available.
 * @param {{ signal?: AbortSignal }} options
 * @returns {Promise<{ updatedAt: string, projects: Project[] }>}
 */
export async function getProjects({ signal } = {}) {
  const endpoint =
    import.meta.env.VITE_PROJECTS_API_URL ||
    `${import.meta.env.BASE_URL}data/projects.json`;
  const response = await fetch(endpoint, {
    signal,
    headers: { Accept: "application/json" },
  });

  if (!response.ok) {
    throw new Error("作品信息暂时无法加载，请稍后重试。");
  }

  const data = await response.json();
  if (!Array.isArray(data.projects) || !data.projects.every(isProject)) {
    throw new Error("作品信息格式有误，请联系工作组。");
  }

  return { updatedAt: data.updatedAt || "", projects: data.projects };
}

function isProject(project) {
  return (
    project &&
    typeof project.id === "string" &&
    Number.isInteger(project.prNumber) &&
    [
      "title",
      "team",
      "author",
      "description",
      "completed",
      "submissionUrl",
    ].every((field) => typeof project[field] === "string") &&
    ["live", "pending"].includes(project.status) &&
    (project.demoUrl === null || isDemoPath(project.demoUrl)) &&
    (project.status !== "live" || isDemoPath(project.demoUrl)) &&
    /^https:\/\/github\.com\//.test(project.submissionUrl)
  );
}

function isDemoPath(value) {
  return typeof value === "string" && /^\/g\/\d+\/$/.test(value);
}
