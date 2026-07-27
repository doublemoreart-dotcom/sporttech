"use client";

import { useEffect } from "react";
import { gsap } from "gsap";

const reduceMotionQuery = "(prefers-reduced-motion: reduce)";
const interactiveSelector = [
  ".site-header a:not(.site-logo)",
  ".metric",
  ".lane",
  ".stage-tag",
  ".view-toggle button",
  ".sort-button",
  "[data-sport-toggle]",
  ".source-row a",
].join(", ");

export function SporttechMotion() {
  useEffect(() => {
    if (window.matchMedia(reduceMotionQuery).matches) return;

    const animateDrawer = (layer: Element) => {
      const backdrop = layer.querySelector(".drawer-backdrop");
      const panel = layer.querySelector(".drawer-panel");
      const handle = layer.querySelector(".drawer-handle");
      const topline = layer.querySelector(".drawer-topline");
      const content = layer.querySelectorAll(".drawer-scroll > *");

      if (backdrop) {
        gsap.fromTo(
          backdrop,
          { opacity: 0 },
          { duration: 0.28, ease: "power2.out", opacity: 1 },
        );
      }

      if (panel) {
        gsap.fromTo(
          panel,
          { opacity: 0, scale: 0.985, yPercent: 100 },
          {
            duration: 0.52,
            ease: "power3.out",
            opacity: 1,
            scale: 1,
            yPercent: 0,
          },
        );
      }

      if (handle) {
        gsap.fromTo(
          handle,
          { opacity: 0, scaleX: 0.55 },
          { delay: 0.2, duration: 0.22, ease: "power2.out", opacity: 1, scaleX: 1 },
        );
      }

      if (topline) {
        gsap.fromTo(
          topline,
          { opacity: 0, y: 10 },
          { delay: 0.12, duration: 0.24, ease: "power2.out", opacity: 1, y: 0 },
        );
      }

      if (content.length > 0) {
        gsap.fromTo(
          content,
          { opacity: 0, y: 18 },
          {
            delay: 0.18,
            duration: 0.32,
            ease: "power2.out",
            opacity: 1,
            stagger: 0.045,
            y: 0,
          },
        );
      }
    };

    document.querySelectorAll(".drawer-layer").forEach(animateDrawer);

    const observer = new MutationObserver((mutations) => {
      mutations.forEach((mutation) => {
        mutation.addedNodes.forEach((node) => {
          if (!(node instanceof Element)) return;
          if (node.matches(".drawer-layer")) {
            animateDrawer(node);
            return;
          }
          node.querySelectorAll(".drawer-layer").forEach(animateDrawer);
        });
      });
    });

    observer.observe(document.body, { childList: true, subtree: true });
    return () => observer.disconnect();
  }, []);

  useEffect(() => {
    if (window.matchMedia(reduceMotionQuery).matches) return;

    const ctx = gsap.context(() => {
      const interactiveElements = gsap.utils.toArray<HTMLElement>(interactiveSelector);
      const disposers = interactiveElements.flatMap((element) => {
        const lift = () => {
          gsap.to(element, {
            duration: 0.18,
            ease: "power2.out",
            scale: 1.012,
            y: -2,
          });
        };
        const settle = () => {
          gsap.to(element, {
            duration: 0.2,
            ease: "power2.out",
            scale: 1,
            y: 0,
          });
        };
        const press = () => {
          gsap.to(element, {
            duration: 0.08,
            ease: "power2.out",
            scale: 0.985,
            y: 0,
          });
        };

        element.addEventListener("pointerenter", lift);
        element.addEventListener("pointerleave", settle);
        element.addEventListener("pointerdown", press);
        element.addEventListener("pointerup", lift);
        element.addEventListener("focus", lift);
        element.addEventListener("blur", settle);

        return [
          () => element.removeEventListener("pointerenter", lift),
          () => element.removeEventListener("pointerleave", settle),
          () => element.removeEventListener("pointerdown", press),
          () => element.removeEventListener("pointerup", lift),
          () => element.removeEventListener("focus", lift),
          () => element.removeEventListener("blur", settle),
        ];
      });

      return () => disposers.forEach((dispose) => dispose());
    });

    return () => ctx.revert();
  }, []);

  useEffect(() => {
    if (window.matchMedia(reduceMotionQuery).matches) return;

    const animateActiveTag = (target: Element) => {
      gsap.fromTo(
        target,
        { scale: 0.98 },
        { duration: 0.22, ease: "back.out(2)", scale: 1 },
      );
    };

    const observer = new MutationObserver((mutations) => {
      mutations.forEach((mutation) => {
        if (
          mutation.type !== "attributes" ||
          mutation.attributeName !== "class" ||
          !(mutation.target instanceof HTMLElement)
        ) {
          return;
        }

        const target = mutation.target;
        if (target.classList.contains("active") && target.matches(".stage-tag, .lane")) {
          animateActiveTag(target);
        }
      });
    });

    document.querySelectorAll(".stage-tag, .lane").forEach((element) => {
      observer.observe(element, { attributes: true, attributeFilter: ["class"] });
    });

    return () => observer.disconnect();
  }, []);

  useEffect(() => {
    if (window.matchMedia(reduceMotionQuery).matches) return;

    const observer = new MutationObserver((mutations) => {
      mutations.forEach((mutation) => {
        if (
          mutation.type !== "attributes" ||
          mutation.attributeName !== "hidden" ||
          !(mutation.target instanceof HTMLElement) ||
          !mutation.target.matches("[data-sport-detail]")
        ) {
          return;
        }

        if (!mutation.target.hidden) {
          gsap.fromTo(
            mutation.target,
            { filter: "blur(2px)", opacity: 0, scale: 0.985, y: -18 },
            {
              duration: 0.34,
              ease: "power3.out",
              filter: "blur(0px)",
              opacity: 1,
              scale: 1,
              y: 0,
            },
          );
        }
      });
    });

    document.querySelectorAll("[data-sport-detail]").forEach((element) => {
      observer.observe(element, { attributes: true, attributeFilter: ["hidden"] });
    });

    return () => observer.disconnect();
  }, []);

  useEffect(() => {
    if (window.matchMedia(reduceMotionQuery).matches) return;

    const ctx = gsap.context(() => {
      gsap.fromTo(
        ".preloader-card",
        { opacity: 0, scale: 0.96, y: 10 },
        { duration: 0.38, ease: "power2.out", opacity: 1, scale: 1, y: 0 },
      );
      gsap.to(".preloader-icon", {
        duration: 0.9,
        ease: "sine.inOut",
        repeat: 1,
        rotate: 4,
        scale: 1.04,
        yoyo: true,
      });
      gsap.set(".motion-reveal", { opacity: 0, y: 18 });
      gsap.set(".site-header", { opacity: 0, y: -12 });
      gsap.set(".metric, .query-step, .lane", { opacity: 0, y: 16 });

      const intro = gsap.timeline({ defaults: { ease: "power2.out" } });
      intro
        .to(".site-header", { duration: 0.42, opacity: 1, y: 0 })
        .to(".motion-reveal", { duration: 0.45, opacity: 1, stagger: 0.08, y: 0 }, "-=0.2")
        .to(".metric", { duration: 0.34, opacity: 1, stagger: 0.06, y: 0 }, "-=0.18")
        .to(".query-step", { duration: 0.32, opacity: 1, stagger: 0.05, y: 0 }, "-=0.18")
        .to(".lane", { duration: 0.3, opacity: 1, stagger: 0.035, y: 0 }, "-=0.16");

      const nav = document.querySelector<HTMLElement>(".site-header nav");
      if (nav && nav.scrollWidth > nav.clientWidth) {
        gsap.fromTo(
          nav,
          { scrollLeft: 0 },
          {
            delay: 1,
            duration: 0.85,
            ease: "power2.inOut",
            scrollLeft: Math.min(70, nav.scrollWidth - nav.clientWidth),
            yoyo: true,
            repeat: 1,
          },
        );
      }
    });

    return () => ctx.revert();
  }, []);

  useEffect(() => {
    if (window.matchMedia(reduceMotionQuery).matches) return;

    const animateLanes = (lanes: Element[]) => {
      if (lanes.length === 0) return;
      gsap.fromTo(
        lanes,
        { opacity: 0, y: 12 },
        {
          duration: 0.24,
          ease: "power2.out",
          opacity: 1,
          stagger: 0.025,
          y: 0,
        },
      );
    };

    const observer = new MutationObserver((mutations) => {
      const lanes = mutations.flatMap((mutation) =>
        Array.from(mutation.addedNodes).flatMap((node) => {
          if (!(node instanceof Element)) return [];
          if (node.matches(".lane")) return [node];
          return Array.from(node.querySelectorAll(".lane"));
        }),
      );
      animateLanes(lanes);
    });

    document.querySelectorAll(".lane-map").forEach((laneMap) => {
      observer.observe(laneMap, { childList: true, subtree: true });
    });

    return () => observer.disconnect();
  }, []);

  return null;
}
